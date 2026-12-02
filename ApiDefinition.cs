using CoreGraphics;
using Foundation;
using ObjCRuntime;
using UIKit;

namespace Arbus.SwiftUI.iOS;

[BaseType(typeof(UIView), Name = "NumericText")]
interface NumericText
{
    [Export("initWithFrame:")]
    NativeHandle Constructor(CGRect frame);

    [Export("text")]
    string Text { get; set; }

    [Export("font")]
    UIFont Font { get; set; }

    [Export("textColor")]
    UIColor TextColor { get; set; }
}