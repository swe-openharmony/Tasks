// Page: TaskEditorPage — new-task editor (5 scenarios)

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { MockDataSource } from '../common/MockDataSource';
import { TasksStore } from '../common/TasksStore';

const TAG = 'TaskEditorPage';

interface PriorityChoice { level: number; ringColor: string; label: string; }
interface TaskEditorFile { priorityChoices: PriorityChoice[]; }

@Entry
@Component
struct TaskEditorPage {
  @State private title: string = '';
  @State private description: string = '';
  @State private dueDate: string = 'No due date';
  @State private startDate: string = 'No start date';
  @State private repeatRule: string = 'Does not repeat';
  @State private listName: string = 'Inbox';
  @State private priorityLevel: number = 0;
  @State private startWarn: boolean = false;

  @State private subtasks: string[] = [];
  @State private subtaskDone: string[] = [];
  @State private reminders: string[] = [];
  @State private tags: string[] = [];

  @State private priorityChoices: PriorityChoice[] = [];

  @State private dueOpen: boolean = false;
  @State private startOpen: boolean = false;
  @State private repeatOpen: boolean = false;
  @State private listOpen: boolean = false;
  @State private tagOpen: boolean = false;
  @State private reminderOpen: boolean = false;
  @State private addingSubtask: boolean = false;
  @State private newSubtaskText: string = '';

  private dueChoices: string[] = ['Today', 'Tomorrow', 'Next week', 'No due date'];
  private startChoices: string[] = ['On due date', 'Day before', 'Week before', 'No start date'];
  private repeatChoices: string[] = ['Daily', 'Weekly', 'Monthly', 'Yearly', 'Does not repeat'];
  private listChoices: string[] = ['Inbox', 'Work', 'Personal'];
  private tagChoices: string[] = ['Home', 'Work', 'Urgent'];
  private reminderChoices: string[] = ['15 minutes before', 'At time of task'];

  aboutToAppear(): void {
    this.loadPriorityChoices();
  }

  private async loadPriorityChoices(): Promise<void> {
    try {
      this.priorityChoices = (await MockDataSource.loadJson<TaskEditorFile>(this, 'mock_task_editor.json')).priorityChoices;
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
    }
  }

  private priorityLabel(): string {
    for (const p of this.priorityChoices) {
      if (p.level === this.priorityLevel) { return p.label; }
    }
    return 'None';
  }

  private async onSave(): Promise<void> {
    const t = this.title.trim();
    if (t.length === 0) {
      router.back();   // empty title → no task created (场景一 step 5)
      return;
    }
    await TasksStore.add(this, t);   // await so the write flushes before返回
    router.back();
  }

  private pickDue(c: string): void {
    this.dueDate = c;
    this.dueOpen = false;
    if (c !== 'No due date' && this.startWarn) { this.startWarn = false; }
  }

  private pickStart(c: string): void {
    const dependsOnDue = c === 'On due date' || c === 'Day before' || c === 'Week before';
    if (dependsOnDue && this.dueDate === 'No due date') {
      this.startWarn = true;     // warn red (场景二 step 4)
    } else {
      this.startWarn = false;
    }
    this.startDate = c;
    this.startOpen = false;
  }

  private pickRepeat(c: string): void {
    this.repeatRule = c === 'Does not repeat' ? c : `Repeats ${c.toLowerCase()}`;
    if (c !== 'Does not repeat' && this.dueDate === 'No due date') {
      this.dueDate = 'Today';    // auto-set due today (场景三 step 2)
    }
    this.repeatOpen = false;
  }

  private toggleTag(t: string): void {
    if (this.tags.includes(t)) {
      this.tags = this.tags.filter((x: string) => x !== t);
    } else {
      this.tags = this.tags.concat([t]);
    }
  }

  private addReminder(c: string): void {
    this.reminders = this.reminders.concat([c]);
    this.reminderOpen = false;
  }

  private removeReminder(c: string): void {
    this.reminders = this.reminders.filter((x: string) => x !== c);
  }

  private commitSubtask(): void {
    const t = this.newSubtaskText.trim();
    if (t.length > 0) {
      this.subtasks = this.subtasks.concat([t]);
      this.newSubtaskText = '';
    }
  }

  private toggleSubtaskDone(t: string): void {
    if (this.subtaskDone.includes(t)) {
      this.subtaskDone = this.subtaskDone.filter((x: string) => x !== t);
    } else {
      this.subtaskDone = this.subtaskDone.concat([t]);
    }
  }

  private removeSubtask(t: string): void {
    this.subtasks = this.subtasks.filter((x: string) => x !== t);
  }

  @Builder
  private TopBar() {
    Row() {
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('💾').fontSize(20).fontColor('#1F1F1F');
      }.width(44).height(44).backgroundColor(Color.Transparent).accessibilityText('Save').margin({ left: 8 })
        .onClick(() => this.onSave());
      Blank().layoutWeight(1);
    }.width('100%').height(64).alignItems(VerticalAlign.Center).backgroundColor('#FFFFFF');
  }

  @Builder
  private TapRow(icon: string, text: string, danger: boolean, onTap: () => void) {
    Row() {
      Text(icon).fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
      Text(text).fontSize(16).fontColor(danger ? '#D93025' : '#1F1F1F').layoutWeight(1).padding({ left: 14, right: 16 });
    }.width('100%').height(72).alignItems(VerticalAlign.Center)
      .border({ width: { bottom: 0.5 }, color: '#E0E0E0' }).onClick(() => onTap());
  }

  @Builder
  private OptionDialog(titleText: string, options: string[], onPick: (c: string) => void) {
    Column() {
      Text(titleText).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1F1F1F').padding(16);
      ForEach(options, (c: string) => {
        Text(c).width('100%').fontSize(15).fontColor('#1F1F1F').padding({ left: 20, right: 20, top: 14, bottom: 14 })
          .onClick(() => onPick(c));
      }, (c: string) => c);
    }.width(320).backgroundColor('#FFFFFF').borderRadius(12).shadow({ radius: 12, color: '#40000000' });
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        this.TopBar();
        Scroll() {
          Column() {
            // Title row + completion checkbox
            Row() {
              Column().width(26).height(26).border({ width: 2, color: '#1A73E8', radius: 4 }).margin({ left: 18, right: 14 });
              TextInput({ placeholder: 'Task name', text: this.title })
                .layoutWeight(1).fontSize(17).placeholderColor('#9AA0A6').fontColor('#1F1F1F')
                .backgroundColor(Color.Transparent).borderRadius(0).padding({ right: 16 })
                .onChange((v: string) => { this.title = v; });
            }.width('100%').height(75).alignItems(VerticalAlign.Center).border({ width: { bottom: 0.5 }, color: '#E0E0E0' });

            // Dynamic rows read @State directly (value-param @Builder would not refresh).
            Row() {
              Text('⏰').fontSize(22).fontColor('#5F6368').width(63).height(72).textAlign(TextAlign.Center);
              Text(this.dueDate).fontSize(16).fontColor('#1F1F1F').layoutWeight(1).padding({ left: 14, right: 16 });
            }.width('100%').height(72).alignItems(VerticalAlign.Center).border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
              .onClick(() => { this.dueOpen = true; });
            Row() {
              Text('📋').fontSize(22).fontColor('#5F6368').width(63).height(72).textAlign(TextAlign.Center);
              Text(this.startDate).fontSize(16).fontColor(this.startWarn ? '#D93025' : '#1F1F1F')
                .layoutWeight(1).padding({ left: 14, right: 16 });
            }.width('100%').height(72).alignItems(VerticalAlign.Center).border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
              .onClick(() => { this.startOpen = true; });
            Row() {
              Text('↻').fontSize(22).fontColor('#5F6368').width(63).height(72).textAlign(TextAlign.Center);
              Text(this.repeatRule).fontSize(16).fontColor('#1F1F1F').layoutWeight(1).padding({ left: 14, right: 16 });
            }.width('100%').height(72).alignItems(VerticalAlign.Center).border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
              .onClick(() => { this.repeatOpen = true; });

            // Priority row
            Row() {
              Text('⚑').fontSize(22).fontColor('#5F6368').width(63).height(72).textAlign(TextAlign.Center);
              Text(`Priority: ${this.priorityLabel()}`).fontSize(16).fontColor('#1F1F1F').margin({ left: 14 });
              Row() {
                ForEach(this.priorityChoices, (p: PriorityChoice) => {
                  Column() {
                    Stack() {
                      Column().width(28).height(28).borderRadius(14).border({ width: 2.5, color: p.ringColor });
                      if (this.priorityLevel === p.level) {
                        Column().width(14).height(14).borderRadius(7).backgroundColor(p.ringColor);
                      }
                    }.width(36).height(36).alignContent(Alignment.Center);
                    Text(p.label).fontSize(9).fontColor('#888888');
                  }.padding(4).onClick(() => { this.priorityLevel = p.level; });
                }, (p: PriorityChoice) => `prio_${p.level}`);
              }.layoutWeight(1).justifyContent(FlexAlign.End).padding({ right: 8 });
            }.width('100%').height(72).alignItems(VerticalAlign.Center).border({ width: { bottom: 0.5 }, color: '#E0E0E0' });

            // List row
            Row() {
              Text('☰').fontSize(22).fontColor('#5F6368').width(63).height(72).textAlign(TextAlign.Center);
              Row() {
                Text(this.listName).fontSize(14).fontColor('#1F1F1F');
              }.padding({ left: 12, right: 12, top: 6, bottom: 6 }).backgroundColor('#E8EAED').borderRadius(16).margin({ left: 14 });
              Blank().layoutWeight(1);
            }.width('100%').height(72).alignItems(VerticalAlign.Center).border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
              .onClick(() => { this.listOpen = true; });

            // Tags row + chips
            this.TapRow('🏷', this.tags.length > 0 ? '' : 'Add tags', false, () => { this.tagOpen = true; });
            if (this.tags.length > 0) {
              Row() {
                ForEach(this.tags, (t: string) => {
                  Row() {
                    Text(t).fontSize(13).fontColor('#1F1F1F');
                    Text(' ✕').fontSize(12).fontColor('#5F6368').onClick(() => this.toggleTag(t));
                  }.padding({ left: 10, right: 10, top: 4, bottom: 4 }).backgroundColor('#E8EAED').borderRadius(12).margin({ left: 8, bottom: 8 });
                }, (t: string) => t);
              }.width('100%').padding({ left: 60 });
            }

            // Reminders row + list
            this.TapRow('🔔', 'Add reminder', false, () => { this.reminderOpen = true; });
            ForEach(this.reminders, (r: string) => {
              Row() {
                Text(r).fontSize(14).fontColor('#1F1F1F').layoutWeight(1).padding({ left: 63 });
                Text('✕').fontSize(16).fontColor('#5F6368').padding({ right: 16 }).onClick(() => this.removeReminder(r));
              }.width('100%').height(44).alignItems(VerticalAlign.Center);
            }, (r: string) => r);

            // Subtask row + inline add + list
            this.TapRow('≡', 'Add subtask', false, () => { this.addingSubtask = true; });
            if (this.addingSubtask) {
              Row() {
                TextInput({ placeholder: 'Subtask', text: this.newSubtaskText })
                  .layoutWeight(1).margin({ left: 60 })
                  .onChange((v: string) => { this.newSubtaskText = v; })
                  .onSubmit(() => this.commitSubtask());
                Text('Add').fontSize(15).fontColor('#1976D2').padding({ left: 16, right: 16 })
                  .onClick(() => this.commitSubtask());
              }.width('100%').margin({ bottom: 8 }).alignItems(VerticalAlign.Center);
            }
            ForEach(this.subtasks, (st: string) => {
              Row() {
                Column().width(22).height(22).border({ width: 2, color: '#1A73E8', radius: 4 })
                  .backgroundColor(this.subtaskDone.includes(st) ? '#1A73E8' : Color.Transparent)
                  .margin({ left: 60, right: 12 }).onClick(() => this.toggleSubtaskDone(st));
                Text(st).fontSize(15).fontColor('#1F1F1F').layoutWeight(1)
                  .decoration({ type: this.subtaskDone.includes(st) ? TextDecorationType.LineThrough : TextDecorationType.None });
                Text('✕').fontSize(16).fontColor('#5F6368').padding({ right: 16 }).onClick(() => this.removeSubtask(st));
              }.width('100%').height(44).alignItems(VerticalAlign.Center);
            }, (st: string) => st);

            // Description
            Row() {
              Text('☰').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
              TextArea({ placeholder: 'Description', text: this.description })
                .layoutWeight(1).fontSize(15).placeholderColor('#9AA0A6').backgroundColor(Color.Transparent)
                .padding({ right: 16 }).onChange((v: string) => { this.description = v; });
            }.width('100%').height(80).alignItems(VerticalAlign.Center).border({ width: { bottom: 0.5 }, color: '#E0E0E0' });

            this.TapRow('📍', 'Add location', false, () => { });
            this.TapRow('📎', 'Add attachment', false, () => { });
          }.width('100%');
        }.layoutWeight(1).width('100%');
      }.width('100%').height('100%').backgroundColor('#FFFFFF');

      if (this.dueOpen) { this.OptionDialog('Due date', this.dueChoices, (c: string) => this.pickDue(c)); }
      if (this.startOpen) { this.OptionDialog('Start date', this.startChoices, (c: string) => this.pickStart(c)); }
      if (this.repeatOpen) { this.OptionDialog('Repeat', this.repeatChoices, (c: string) => this.pickRepeat(c)); }
      if (this.listOpen) { this.OptionDialog('Lists', this.listChoices, (c: string) => { this.listName = c; this.listOpen = false; }); }
      if (this.reminderOpen) { this.OptionDialog('Add reminder', this.reminderChoices, (c: string) => this.addReminder(c)); }
      if (this.tagOpen) {
        Column() {
          Text('Tags').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#1F1F1F').padding(16);
          ForEach(this.tagChoices, (t: string) => {
            Row() {
              Text(t).fontSize(15).fontColor('#1F1F1F').layoutWeight(1);
              if (this.tags.includes(t)) { Text('✓').fontSize(16).fontColor('#1976D2'); }
            }.width('100%').padding({ left: 20, right: 20, top: 14, bottom: 14 }).onClick(() => this.toggleTag(t));
          }, (t: string) => t);
          Text('Done').fontSize(15).fontColor('#1976D2').padding(16).alignSelf(ItemAlign.End)
            .onClick(() => { this.tagOpen = false; });
        }.width(320).backgroundColor('#FFFFFF').borderRadius(12).shadow({ radius: 12, color: '#40000000' });
      }
    }.width('100%').height('100%');
  }
}
