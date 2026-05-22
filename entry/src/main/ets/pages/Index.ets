// ====================================================================
// Page: Index (Tasks L0 Home — My Tasks empty state)
// Android baseline: D:/OH-Appforge/_doc_screenshots_v2/Tasks/L0_home.png
// Layout contract:
//   - Top bar: "My Tasks" (blue) + gear ⚙ (right)
//   - Center empty state: gray inbox icon + "There are no tasks here."
//   - Bottom toolbar (lavender): ≡ (drawer) | 🔍 search | ⇅ sort | 🎤 voice
//     | ⋮ overflow ............ FAB '+' (blue)
// Navigation:
//   - FAB '+' tap → TaskEditorPage (new task)
// ====================================================================

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG = 'TasksIndex';

@Entry
@Component
struct Index {
  aboutToAppear(): void {
    hilog.info(0x0000, TAG, 'Tasks L0 home mounted');
  }

  @Builder
  private TopBar() {
    Row() {
      Text('My Tasks').fontSize(22).fontWeight(FontWeight.Medium).fontColor('#1E88E5')
        .layoutWeight(1).margin({ left: 16 });
      Text('⚙').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: settings'));
    }
    .width('100%').height(56).alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF');
  }

  @Builder
  private EmptyState() {
    Column() {
      // Inbox glyph (gray square stylized as Text)
      Text('▭').fontSize(96).fontColor('#BBBBBB').margin({ bottom: 8 });
      Text('There are no tasks here.').fontSize(18).fontColor('#444444');
    }
    .width('100%').layoutWeight(1)
    .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center);
  }

  @Builder
  private BottomBar() {
    Row() {
      Text('≡').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: drawer'));
      Text('🔍').fontSize(20).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: search'));
      Text('⇅').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: sort'));
      Text('🎤').fontSize(20).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: voice'));
      Text('⋮').fontSize(22).fontColor('#1F1F1F').width(40).height(48).textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: overflow'));
      Blank().layoutWeight(1);
      Button({ type: ButtonType.Normal, stateEffect: true }) {
        Text('+').fontSize(28).fontColor('#FFFFFF');
      }
      .width(60).height(60).borderRadius(16).backgroundColor('#1E88E5')
      .margin({ right: 16 })
      .accessibilityText('Add task')
      .onClick(() => {
        hilog.info(0x0000, TAG, 'FAB → TaskEditorPage');
        router.pushUrl({ url: 'pages/TaskEditorPage' });
      });
    }
    .width('100%').height(76)
    .padding({ left: 4 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#EFEAF5');
  }

  build() {
    Column() {
      this.TopBar();
      this.EmptyState();
      this.BottomBar();
    }
    .width('100%').height('100%').backgroundColor('#FFFFFF');
  }
}
