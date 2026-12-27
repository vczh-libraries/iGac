#include "Window.h"
#include "../MacShared/gac_include.h"

class SampleWindow : public GuiWindow
{
    void Place(GuiControl* control, vint y, vint height)
    {
        control->GetBoundsComposition()->SetExpectedBounds(vl::presentation::Rect(0, 0, 0, height));
        control->GetBoundsComposition()->SetAlignmentToParent(Margin(18, y, 18, -1));
        AddChild(control);
    }

public:
    GuiTextList* entries = new GuiTextList(ThemeName::TextList);
    GuiComboBoxListControl* menu;
    vint clicks = 0;
    vint maxPoints = 0;
    vint canceled = 0;

    SampleWindow() : GuiWindow(ThemeName::SystemFrameWindow)
    {
        SetText(L"iGac");
        SetAcceptPointEvents(true);
        auto banner = new GuiBoundsComposition;
        banner->SetExpectedBounds(vl::presentation::Rect(0, 0, 0, 66));
        banner->SetAlignmentToParent(Margin(18, 14, 18, -1));
        auto background = vl::Ptr(GuiGradientBackgroundElement::Create());
        background->SetColors(Color(32, 78, 105), Color(23, 106, 114));
        background->SetShape({ElementShapeType::RoundRect, 16, 16});
        banner->SetOwnedElement(background);
        GetContainerComposition()->AddChild(banner);

        auto symbol = [UIImage systemImageNamed:@"paperplane.fill"
                             withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:32]];
        auto data = UIImagePNGRepresentation([symbol imageWithTintColor:UIColor.whiteColor renderingMode:UIImageRenderingModeAlwaysOriginal]);
        auto icon = vl::Ptr(GuiImageFrameElement::Create());
        auto image = GetCurrentController()->ImageService()->CreateImageFromMemory((void*)data.bytes, data.length);
        CHECK_ERROR(image, L"Cannot load the sample icon.");
        icon->SetImage(image);
        icon->SetStretch(true);
        auto box = new GuiBoundsComposition;
        box->SetExpectedBounds(vl::presentation::Rect(16, 17, 48, 49));
        box->SetOwnedElement(icon);
        banner->AddChild(box);

        auto title = new GuiLabel(ThemeName::Label);
        auto font = GetDisplayFont();
        font.size = 20;
        font.bold = true;
        title->SetFont(font);
        title->SetTextColor(Color(255, 255, 255));
        title->SetText(L"旅行手记  /  Travel notes");
        title->GetBoundsComposition()->SetAlignmentToParent(Margin(60, 19, 0, 0));
        banner->AddChild(title->GetBoundsComposition());

        auto button = new GuiButton(ThemeName::Button);
        button->SetText(L"打卡  ·  0");
        button->Clicked.AttachLambda([this, button](GuiGraphicsComposition*, GuiEventArgs&) {
            button->SetText(L"打卡  ·  " + itow(++clicks));
        });
        Place(button, 94, 46);

        auto choices = new GuiTextList(ThemeName::TextList);
        choices->SetHorizontalAlwaysVisible(false);
        for (auto name : {L"全部  All", L"城市  Cities", L"海边  Coast"})
            choices->GetItems().Add(vl::Ptr(new list::TextItem(name)));
        menu = new GuiComboBoxListControl(ThemeName::ComboBox, choices);
        menu->SetSelectedIndex(0);
        Place(menu, 152, 46);

        auto input = new GuiSinglelineTextBox(ThemeName::SinglelineTextBox);
        input->SetText(L"下一站  Next stop");
        Place(input, 210, 44);

        font.size = 19;
        font.bold = false;
        entries->SetFont(font);
        entries->SetHorizontalAlwaysVisible(false);
        entries->GetBoundsComposition()->SetAlignmentToParent(Margin(18, 270, 18, 16));
        AddChild(entries);
        const wchar_t* places[] = { L"东京  Tokyo", L"横滨  Yokohama", L"镰仓  Kamakura", L"箱根  Hakone",
                                    L"静冈  Shizuoka", L"名古屋  Nagoya", L"京都  Kyoto", L"大阪  Osaka" };
        for (vint i = 0; i < 80; i++)
            entries->GetItems().Add(vl::Ptr(new list::TextItem(itow(i + 1) + L"     " + places[i % 8])));

        for (auto control : {static_cast<GuiControl*>(this), static_cast<GuiControl*>(entries)})
        {
            auto receiver = control->GetBoundsComposition()->GetEventReceiver();
            receiver->pointAction.AttachLambda([this](GuiGraphicsComposition*, GuiPointEventArgs& args) {
                if (args.activePointCount > maxPoints) maxPoints = args.activePointCount;
            });
            receiver->pointSequenceEnded.AttachLambda([this](GuiGraphicsComposition*, GuiPointSequenceEndedEventArgs& args) {
                if (args.reason == PointSequenceEndReason::Canceled_PlatformCanceled) canceled++;
            });
        }
    }
};

@interface SampleView : GacView
@end
@implementation SampleView
- (BOOL)isAccessibilityElement { return YES; }
- (NSString*)accessibilityIdentifier { return @"travel"; }
- (NSString*)accessibilityLabel { return @"旅行手记  Travel notes"; }
- (NSString*)accessibilityValue
{
    auto sample = static_cast<SampleWindow*>(GetApplication()->GetMainWindow());
    if (!sample) return nil;
    return [NSString stringWithFormat:@"clicks=%ld scroll=%ld choice=%ld open=%d points=%ld contacts=%ld canceled=%ld frames=%ld scale=%g",
        (long)sample->clicks, (long)sample->entries->GetViewPosition().y, (long)sample->menu->GetSelectedIndex(),
        sample->menu->GetSubMenuOpening(), (long)sample->maxPoints, (long)self.host->ContactCount(),
        (long)sample->canceled, (long)self.host->frames, self.host->GetScalingX()];
}
@end

void GuiMain()
{
    RunGacWindow<SampleWindow>();
}

int main(int argc, char** argv)
{
    return RunIOS(argc, argv, SampleView.class);
}
