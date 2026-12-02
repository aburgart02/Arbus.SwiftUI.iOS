import SwiftUI
import UIKit

private final class TextStyle: ObservableObject {
    @Published var text = ""
    @Published var font = UIFont.preferredFont(forTextStyle: .body)
    @Published var color = UIColor.label
}

@available(iOS 17, *)
private struct AnimatedText: View {
    @ObservedObject var style: TextStyle

    var body: some View {
        Text(verbatim: style.text)
            .font(Font(style.font))
            .foregroundStyle(Color(uiColor: style.color))
            .fixedSize()
            .contentTransition(.numericText())
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

@objc(NumericText)
public final class NumericText: UIView {
    private let style = TextStyle()
    private let label = UILabel()

    @objc public var text: String {
        get { style.text }
        set {
            guard newValue != style.text else { return }

            let animate = label.text != nil
                && window != nil
                && !UIAccessibility.isReduceMotionEnabled

            label.text = newValue

            if #available(iOS 17, *), animate {
                withAnimation {
                    style.text = newValue
                }
            } else {
                style.text = newValue
            }

            invalidateIntrinsicContentSize()
        }
    }

    @objc public var font: UIFont {
        get { style.font }
        set {
            style.font = newValue
            label.font = newValue
            invalidateIntrinsicContentSize()
        }
    }

    @objc public var textColor: UIColor {
        get { style.color }
        set {
            style.color = newValue
            label.textColor = newValue
        }
    }

    public override var intrinsicContentSize: CGSize {
        label.intrinsicContentSize
    }

    @objc public convenience init() {
        self.init(frame: .zero)
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        label.font = style.font

        let content: UIView
        if #available(iOS 17, *) {
            content = UIHostingConfiguration { AnimatedText(style: style) }
                .margins(.all, 0)
                .minSize(width: 0, height: 0)
                .makeContentView()
        } else {
            content = label
        }

        content.frame = bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }
}