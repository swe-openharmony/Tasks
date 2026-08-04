// Page: Index

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { TaskRecord, TasksStore } from '../common/TasksStore';

const TAG = 'TasksIndex';

@Entry
@Component
struct Index {
  @State private tasks: TaskRecord[] = [];

  aboutToAppear(): void {
    this.reload();
  }

  onPageShow(): void {
    this.reload();   // reflect tasks created in the editor on return
  }

  private async reload(): Promise<void> {
    try {
      this.tasks = await TasksStore.load(this);
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
    }
  }

  @Builder
  private TopBar() {
    Row() {
      Text('My Tasks').fontSize(22).fontWeight(FontWeight.Medium).fontColor('#1E88E5')
        .layoutWeight(1).margin({ left: 16 });
      Text('⚙').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center);
    }
    .width('100%').height(56).alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF');
  }

  @Builder
  private BottomBar() {
    Row() {
      Text('≡').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center);
      Text('🔍').fontSize(20).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center);
      Text('⇅').fontSize(22).fontColor('#1F1F1F').width(48).height(48).textAlign(TextAlign.Center);
      Blank().layoutWeight(1);
      Button({ type: ButtonType.Normal, stateEffect: true }) {
        Text('+').fontSize(28).fontColor('#FFFFFF');
      }
      .width(60).height(60).borderRadius(16).backgroundColor('#1E88E5').margin({ right: 16 })
      .accessibilityText('Add task')
      .onClick(() => {
        hilog.info(0x0000, TAG, 'FAB → TaskEditorPage');
        router.pushUrl({ url: 'pages/TaskEditorPage' });
      });
    }
    .width('100%').height(76).padding({ left: 4 }).alignItems(VerticalAlign.Center).backgroundColor('#EFEAF5');
  }

  build() {
    Column() {
      this.TopBar();
      if (this.tasks.length === 0) {
        Column() {
          Text('▭').fontSize(96).fontColor('#BBBBBB').margin({ bottom: 8 });
          Text('There are no tasks here.').fontSize(18).fontColor('#444444');
        }.width('100%').layoutWeight(1).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center);
      } else {
        List() {
          ForEach(this.tasks, (task: TaskRecord) => {
            ListItem() {
              Row() {
                Text(task.completed ? '☑' : '☐').fontSize(24).margin({ left: 16, right: 16 });
                Column() {
                  Text(task.title).fontSize(16).fontColor('#1F1F1F').width('100%');
                  Text(`${task.listName} · ${task.dueDate}`).fontSize(12)
                    .fontColor('#666666').width('100%');
                  if (task.dueDate === 'Tomorrow') {
                    Text('Due tomorrow').fontSize(12).fontColor('#666666').width('100%');
                  }
                  if (task.tags.length > 0) {
                    Text(task.tags.join(', ')).fontSize(12).fontColor('#666666').width('100%');
                  }
                }.layoutWeight(1).alignItems(HorizontalAlign.Start);
              }.width('100%').height(64).alignItems(VerticalAlign.Center)
                .border({ width: { bottom: 0.5 }, color: '#EEEEEE' })
                .onClick(() => router.pushUrl({ url: 'pages/TaskEditorPage', params: { taskId: task.id } }));
            }
          }, (task: TaskRecord) => task.id);
        }.layoutWeight(1).width('100%');
      }
      this.BottomBar();
    }
    .width('100%').height('100%').backgroundColor('#FFFFFF');
  }
}
