#include "Window.h"
#include "../MacShared/gac_include.h"

class SampleWindow : public GuiWindow
{
    void Place(GuiControl* control, vint height)
    {
        control->GetBoundsComposition()->SetExpectedBounds(vl::presentation::Rect(0, 0, 0, height));
        AddChild(control);
    }

public:
    GuiTextList* entries = new GuiTextList(ThemeName::TextList);
    GuiComboBoxListControl* menu;
    GuiSinglelineTextBox* input = new GuiSinglelineTextBox(ThemeName::SinglelineTextBox);
    GuiSinglelineTextBox* password = new GuiSinglelineTextBox(ThemeName::SinglelineTextBox);
    GuiMultilineTextBox* notes = new GuiMultilineTextBox(ThemeName::MultilineTextBox);
    vint clicks = 0;
    vint maxPoints = 0;
    vint canceled = 0;
    bool clearOnReturn = [NSProcessInfo.processInfo.arguments containsObject:@"-clearOnReturn"];

    SampleWindow() : GuiWindow(ThemeName::SystemFrameWindow)
    {
        SetText(L"iGac");
        SetAcceptPointEvents(true);
        auto banner = new GuiBoundsComposition;
        banner->SetExpectedBounds(vl::presentation::Rect(0, 0, 0, 66));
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
        Place(button, 46);

        auto choices = new GuiTextList(ThemeName::TextList);
        choices->SetHorizontalAlwaysVisible(false);
        for (auto name : {L"全部  All", L"城市  Cities", L"海边  Coast"})
            choices->GetItems().Add(vl::Ptr(new list::TextItem(name)));
        menu = new GuiComboBoxListControl(ThemeName::ComboBox, choices);
        menu->SetSelectedIndex(0);
        Place(menu, 46);

        input->SetText(L"下一站  Next stop");
        Place(input, 44);
        password->SetPasswordChar(L'•');
        password->SetText(L"1234");
        Place(password, 44);
        for (auto line : {input, password})
        {
            line->GetFocusableComposition()->GetEventReceiver()->keyDown.AttachLambda([this, line](GuiGraphicsComposition*, GuiKeyEventArgs& args) {
                if (args.code == VKEY::KEY_RETURN && clearOnReturn)
                {
                    clearOnReturn = false;
                    line->SetText(L"");
                }
            });
        }
        notes->SetHorizontalAlwaysVisible(false);
        notes->SetVerticalAlwaysVisible(false);
        Place(notes, 64);

        font.size = 19;
        font.bold = false;
        entries->SetFont(font);
        entries->SetHorizontalAlwaysVisible(false);
        AddChild(entries);
        GetContainerComposition()->CachedBoundsChanged.AttachLambda([this, banner, button](GuiGraphicsComposition* sender, GuiEventArgs&) {
            auto bounds = sender->GetCachedBounds();
            bool wide = bounds.Width() >= 650;
            bool compact = bounds.Height() < 350;
            vint inset = wide ? bounds.Width() / 2 + 8 : 18;
            banner->SetVisible(!compact);
            banner->SetAlignmentToParent(Margin(18, 14, inset, -1));
            button->GetBoundsComposition()->SetAlignmentToParent(Margin(18, compact ? 6 : 94, inset, -1));
            menu->SetVisible(!compact);
            menu->GetBoundsComposition()->SetAlignmentToParent(Margin(18, 152, inset, -1));
            input->GetBoundsComposition()->SetAlignmentToParent(Margin(18, compact ? 60 : 210, inset + 108, -1));
            password->GetBoundsComposition()->SetAlignmentToParent(Margin(bounds.Width() - inset - 98, compact ? 60 : 210, inset, -1));
            entries->GetBoundsComposition()->SetAlignmentToParent(Margin(inset, wide ? 14 : compact ? 116 : 270, 18, 92));
            notes->GetBoundsComposition()->SetAlignmentToParent(Margin(inset, -1, 18, 16));
        });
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
{
    long pausedFrames, pausedTicks, backgroundFrames, backgroundTicks, resumes;
}

- (void)didMoveToWindow
{
    [super didMoveToWindow];
    auto center = NSNotificationCenter.defaultCenter;
    [center removeObserver:self];
    if (!self.window) return;
    [center addObserver:self selector:@selector(paused:) name:UISceneDidEnterBackgroundNotification object:self.window.windowScene];
    [center addObserver:self selector:@selector(resumed:) name:UISceneWillEnterForegroundNotification object:self.window.windowScene];
}

- (void)paused:(NSNotification*)note
{
    pausedFrames = self.host->frames;
    pausedTicks = self.host->ticks;
}

- (void)resumed:(NSNotification*)note
{
    if (!pausedTicks) return;
    resumes++;
    backgroundFrames = self.host->frames - pausedFrames;
    backgroundTicks = self.host->ticks - pausedTicks;
}

- (NSString*)noteText
{
    auto sample = static_cast<SampleWindow*>(GetApplication()->GetMainWindow());
    return ios::WStringToNSString(sample->notes->GetText());
}

- (NSString*)stopText
{
    auto sample = static_cast<SampleWindow*>(GetApplication()->GetMainWindow());
    return ios::WStringToNSString(sample->input->GetText());
}

- (void)clearOnNextReturn
{
    static_cast<SampleWindow*>(GetApplication()->GetMainWindow())->clearOnReturn = true;
}

- (void)setStopText:(NSString*)text
{
    static_cast<SampleWindow*>(GetApplication()->GetMainWindow())->input->SetText(ios::ToGacString(text));
}

- (void)setNoteText:(NSString*)text
{
    static_cast<SampleWindow*>(GetApplication()->GetMainWindow())->notes->SetText(ios::ToGacString(text));
}

- (void)setCodeText:(NSString*)text
{
    static_cast<SampleWindow*>(GetApplication()->GetMainWindow())->password->SetText(ios::ToGacString(text));
}

- (BOOL)codeMatches:(NSString*)text
{
    return static_cast<SampleWindow*>(GetApplication()->GetMainWindow())->password->GetText() == ios::ToGacString(text);
}

- (BOOL)isAccessibilityElement { return YES; }
- (NSString*)accessibilityIdentifier { return @"travel"; }
- (NSString*)accessibilityLabel { return @"旅行手记  Travel notes"; }
- (NSString*)accessibilityValue
{
    auto sample = static_cast<SampleWindow*>(GetApplication()->GetMainWindow());
    if (!sample) return nil;
    auto bounds = sample->notes->GetBoundsComposition()->GetGlobalBounds();
    return [NSString stringWithFormat:@"clicks=%ld scroll=%ld choice=%ld open=%d points=%ld contacts=%ld canceled=%ld frames=%ld scale=%g left=%ld top=%ld bottom=%ld ticks=%ld bgFrames=%ld bgTicks=%ld resumes=%ld stop=%@ notes=%@",
        (long)sample->clicks, (long)sample->entries->GetViewPosition().y, (long)sample->menu->GetSelectedIndex(),
        sample->menu->GetSubMenuOpening(), (long)sample->maxPoints, (long)self.host->ContactCount(),
        (long)sample->canceled, (long)self.host->frames, self.host->GetScalingX(),
        (long)bounds.x1, (long)bounds.y1, (long)bounds.y2, (long)self.host->ticks, backgroundFrames, backgroundTicks, resumes, self.stopText, self.noteText];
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
