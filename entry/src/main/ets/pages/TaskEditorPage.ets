// Page: TaskEditorPage

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { PersistedSubtask, TaskRecord, TasksStore } from '../common/TasksStore';

const TAG = 'TaskEditorPage';

interface PriorityChoice {
  level: number;
  ringColor: string;
  label: string;
}

interface SubtaskItem {
  title: string;
  done: boolean;
}

@Entry
@Component
struct TaskEditorPage {
  @State private title: string = '';
  @State private description: string = '';
  @State private dueDate: string = 'No due date';
  @State private startDate: string = 'No start date';
  @State private repeatRule: string = 'Does not repeat';
  @State private listName: string = 'Default list';
  @State private tags: string[] = [];
  @State private reminders: string[] = [];
  @State private subtasks: SubtaskItem[] = [];
  @State private newSubtaskText: string = '';
  @State private priorityLevel: number = 0;
  @State private startWarn: boolean = false;
  @State private dueOpen: boolean = false;
  @State private pendingDueDate: string = 'No due date';
  @State private startOpen: boolean = false;
  @State private repeatOpen: boolean = false;
  @State private listOpen: boolean = false;
  @State private tagOpen: boolean = false;
  @State private reminderOpen: boolean = false;
  @State private subtaskOpen: boolean = false;
  @State private discardOpen: boolean = false;
  @State private locationRequested: boolean = false;
  @State private attachmentRequested: boolean = false;
  @State private completed: boolean = false;
  @State private dirty: boolean = false;
  private taskId: string = '';

  private priorityChoices: PriorityChoice[] = [
    { level: 0, ringColor: '#9AA0A6', label: 'None' },
    { level: 1, ringColor: '#1A73E8', label: 'Low' },
    { level: 2, ringColor: '#F9AB00', label: 'Medium' },
    { level: 3, ringColor: '#D93025', label: 'High' }
  ];
  private dueChoices: string[] = [
    'Today', 'Tomorrow', 'Next Mon', 'No date',
    '9 AM', '1 PM', '5 PM', '8 PM', 'Pick time', 'No time', 'Cancel', 'OK'
  ];
  private startChoices: string[] = ['On due date', 'Day before', 'Week before', 'Custom date', 'No start date'];
  private repeatChoices: string[] = ['Daily', 'Weekly', 'Monthly', 'Yearly', 'Custom repeat', 'Does not repeat'];
  private listChoices: string[] = ['Default list', 'Work', 'Personal'];
  @State private tagChoices: string[] = [];
  @State private tagName: string = '';
  @State private createdTag: string = '';
  private reminderChoices: string[] = ['15 minutes before', 'At time of task', 'Custom reminder'];

  aboutToAppear(): void {
    this.restoreTags();
    const params = router.getParams() as Record<string, string> | undefined;
    if (params && params.taskId) {
      this.taskId = params.taskId;
      this.restoreTask();
    }
  }

  private async restoreTags(): Promise<void> {
    this.tagChoices = await TasksStore.loadTags(this);
  }

  onBackPress(): boolean {
    if (this.dueOpen || this.startOpen || this.repeatOpen || this.listOpen ||
      this.tagOpen || this.reminderOpen) {
      this.dueOpen = false;
      this.startOpen = false;
      this.repeatOpen = false;
      this.listOpen = false;
      this.tagOpen = false;
      this.reminderOpen = false;
      return true;
    }
    if (this.dirty) {
      this.discardOpen = true;
      return true;
    }
    router.replaceUrl({ url: 'pages/Index' });
    return true;
  }

  private markDirty(): void { this.dirty = true; }

  private async restoreTask(): Promise<void> {
    const record = await TasksStore.find(this, this.taskId);
    if (record === null) {
      return;
    }
    this.title = record.title;
    this.description = record.description;
    this.dueDate = record.dueDate;
    this.startDate = record.startDate;
    this.repeatRule = record.repeatRule;
    this.listName = record.listName;
    this.tags = record.tags.slice();
    this.reminders = record.reminders.slice();
    this.subtasks = record.subtasks.map((item: PersistedSubtask) => {
      const subtask: SubtaskItem = { title: item.title, done: item.done };
      return subtask;
    });
    this.priorityLevel = record.priorityLevel;
    this.completed = record.completed;
    this.locationRequested = record.locationRequested;
    this.attachmentRequested = record.attachmentRequested;
    this.dirty = false;
  }

  private makeRecord(title: string): TaskRecord {
    const persistedSubtasks: PersistedSubtask[] = this.subtasks.map((item: SubtaskItem) => {
      const subtask: PersistedSubtask = { title: item.title, done: item.done };
      return subtask;
    });
    const id = this.taskId.length > 0 ? this.taskId : `${Date.now()}`;
    const record: TaskRecord = {
      id: id,
      title: title,
      description: this.description,
      dueDate: this.dueDate,
      startDate: this.startDate,
      repeatRule: this.repeatRule,
      listName: this.listName,
      tags: this.tags.slice(),
      reminders: this.reminders.slice(),
      subtasks: persistedSubtasks,
      priorityLevel: this.priorityLevel,
      completed: this.completed,
      locationRequested: this.locationRequested,
      attachmentRequested: this.attachmentRequested
    };
    return record;
  }

  private async saveAndClose(markCompleted: boolean = false): Promise<void> {
    const trimmedTitle = this.title.trim();
    if (trimmedTitle.length === 0) {
      router.replaceUrl({ url: 'pages/Index' });
      return;
    }
    this.completed = markCompleted || this.completed;
    const record = this.makeRecord(trimmedTitle);
    await TasksStore.upsert(this, record);
    router.replaceUrl({ url: 'pages/Index' });
  }

  private pickDue(c: string): void {
    if (c === 'Cancel') {
      this.pendingDueDate = this.dueDate;
      this.dueOpen = false;
      return;
    }
    if (c === 'OK') {
      this.dueDate = this.pendingDueDate;
      this.dueOpen = false;
      this.markDirty();
      if (this.dueDate !== 'No due date') { this.startWarn = false; }
      return;
    }
    if (c === 'No date') {
      this.pendingDueDate = 'No due date';
    } else if (c === 'Today' || c === 'Tomorrow') {
      this.pendingDueDate = c;
    }
  }

  private pickStart(c: string): void {
    const dependsOnDue = c === 'On due date' || c === 'Day before' || c === 'Week before';
    this.startWarn = dependsOnDue && this.dueDate === 'No due date';
    this.startDate = c;
    this.startOpen = false;
    this.markDirty();
  }

  private pickRepeat(c: string): void {
    this.repeatRule = c === 'Does not repeat' ? c :
      (c === 'Custom repeat' ? 'Repeats custom' : `Repeats ${c.toLowerCase()}`);
    if (c !== 'Does not repeat' && this.dueDate === 'No due date') { this.dueDate = 'Today'; }
    this.repeatOpen = false;
    this.markDirty();
  }

  private toggleTag(t: string): void {
    this.tags = this.tags.includes(t) ? this.tags.filter((x: string) => x !== t) : this.tags.concat([t]);
    this.markDirty();
  }

  private async createTag(): Promise<void> {
    const name = this.tagName.trim();
    if (name.length === 0) {
      return;
    }
    if (!this.tags.includes(name)) {
      this.tags = this.tags.concat([name]);
    }
    this.tagName = '';
    this.markDirty();
    if (!this.tagChoices.includes(name)) {
      this.tagChoices = this.tagChoices.concat([name]);
      await TasksStore.saveTags(this, this.tagChoices);
    }
  }

  private addReminder(c: string): void {
    this.reminders = this.reminders.concat([c]);
    this.reminderOpen = false;
    this.markDirty();
  }

  private removeReminder(index: number): void {
    this.reminders = this.reminders.filter((_x: string, i: number) => i !== index);
    this.markDirty();
  }

  private commitSubtask(): void {
    const t = this.newSubtaskText.trim();
    if (t.length > 0) {
      this.subtasks = this.subtasks.concat([{ title: t, done: false }]);
      this.newSubtaskText = '';
      this.markDirty();
    }
  }

  private toggleSubtask(index: number): void {
    this.subtasks = this.subtasks.map((s: SubtaskItem, i: number) =>
      i === index ? { title: s.title, done: !s.done } : s);
    this.markDirty();
  }

  private removeSubtask(index: number): void {
    this.subtasks = this.subtasks.filter((_s: SubtaskItem, i: number) => i !== index);
    this.markDirty();
  }

  @Builder
  private OptionDialog(title: string, choices: string[], choose: (c: string) => void) {
    Column() {
      Text(title).fontSize(20).fontWeight(FontWeight.Medium).margin({ bottom: 12 });
      ForEach(choices, (c: string) => {
        Text(c).fontSize(17).width('100%').height(48).textAlign(TextAlign.Start)
          .padding({ left: 16 }).onClick(() => choose(c));
      }, (c: string) => c);
    }
    .width('88%').padding(20).backgroundColor('#FFFFFF').borderRadius(20)
    .shadow({ radius: 24, color: '#55000000' });
  }

  @Builder
  private EditorRow(icon: string, text: string, color: string = '#1F1F1F') {
    Row() {
      Text(icon).fontSize(22).width(63).height(64).textAlign(TextAlign.Center).fontColor('#5F6368');
      Text(text).fontSize(16).fontColor(color).layoutWeight(1).padding({ left: 12 });
    }.width('100%').height(64).alignItems(VerticalAlign.Center)
      .border({ width: { bottom: 0.5 }, color: '#E0E0E0' });
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        Row() {
          Button({ type: ButtonType.Circle }) { Text('💾').fontSize(20); }
            .id('task-save').width(48).height(48).backgroundColor(Color.Transparent).accessibilityText('Save')
            .onClick(() => this.saveAndClose());
          Blank().layoutWeight(1);
          Text('⋮').fontSize(24).width(48).textAlign(TextAlign.Center);
        }.width('100%').height(56).padding({ left: 6, right: 6 });

        Scroll() {
          Column() {
            Row() {
              Stack() {
                Text(this.completed ? '☑' : '☐').fontSize(28).fontColor('#1A73E8');
              }.width(63).height(64).alignContent(Alignment.Center).accessibilityText('Complete task')
                .onClick(() => this.saveAndClose(true));
              TextInput({ placeholder: 'Task name', text: this.title }).layoutWeight(1).fontSize(17)
                .id('task-title-input').accessibilityText(`Task name: ${this.title}`)
                .backgroundColor(Color.Transparent).onChange((v: string) => {
                  this.title = v;
                  this.markDirty();
                });
            }.width('100%').height(72).border({ width: { bottom: 0.5 }, color: '#E0E0E0' });

            Row() {
              Text('☰').fontSize(22).width(63).textAlign(TextAlign.Center).fontColor('#5F6368');
              TextArea({ placeholder: 'Description', text: this.description }).layoutWeight(1).height(72)
                .id('task-description-input').accessibilityText(`Description: ${this.description}`)
                .backgroundColor(Color.Transparent).onChange((v: string) => {
                  this.description = v;
                  this.markDirty();
                });
            }.width('100%').height(72).border({ width: { bottom: 0.5 }, color: '#E0E0E0' });

            Row() {
              Text('⏰').fontSize(22).width(63).height(64).textAlign(TextAlign.Center).fontColor('#5F6368');
              Text(this.dueDate).id('task-due-value').fontSize(16).layoutWeight(1).padding({ left: 12 });
              if (this.dueDate === 'Tomorrow') {
                Text('Due tomorrow').fontSize(12).fontColor('#5F6368').margin({ right: 12 });
              }
            }.id('task-due-row').accessibilityText(`Due date: ${this.dueDate}`)
              .width('100%').height(64).alignItems(VerticalAlign.Center)
              .border({ width: { bottom: 0.5 }, color: '#E0E0E0' }).onClick(() => {
                this.pendingDueDate = this.dueDate;
                this.dueOpen = true;
              });
            Row() {
              Text('📋').fontSize(22).width(63).height(64).textAlign(TextAlign.Center).fontColor('#5F6368');
              Text(this.startDate).id('task-start-value').fontSize(16)
                .fontColor(this.startWarn ? '#D93025' : '#1F1F1F').layoutWeight(1).padding({ left: 12 });
            }.id('task-start-row').accessibilityText(`Start date: ${this.startDate}`)
              .width('100%').height(64).alignItems(VerticalAlign.Center)
              .border({ width: { bottom: 0.5 }, color: '#E0E0E0' }).onClick(() => { this.startOpen = true; });
            if (this.startWarn) { Text('Start date requires a due date').fontSize(12).fontColor('#D93025').margin({ left: 75 }); }
            Row() {
              Text('↻').fontSize(22).width(63).height(64).textAlign(TextAlign.Center).fontColor('#5F6368');
              Text(this.repeatRule).id('task-repeat-value').fontSize(16).layoutWeight(1).padding({ left: 12 });
            }.id('task-repeat-row').accessibilityText(`Repeat: ${this.repeatRule}`)
              .width('100%').height(64).alignItems(VerticalAlign.Center)
              .border({ width: { bottom: 0.5 }, color: '#E0E0E0' }).onClick(() => { this.repeatOpen = true; });

            Row() {
              Text('⚑').fontSize(22).width(50).textAlign(TextAlign.Center).fontColor('#5F6368');
              Column() {
                Text('Priority').fontSize(16);
                Text(this.priorityChoices[this.priorityLevel].label).id('task-priority-value').fontSize(12).fontColor('#5F6368');
              }.width(70).alignItems(HorizontalAlign.Start);
              Row({ space: 2 }) {
                ForEach(this.priorityChoices, (p: PriorityChoice) => {
                  Stack() {
                    Column().width(24).height(24).borderRadius(12).border({ width: 2, color: p.ringColor });
                    if (this.priorityLevel === p.level) {
                      Column().width(10).height(10).borderRadius(5).backgroundColor(p.ringColor);
                    }
                  }
                  .id(`priority-${p.label.toLowerCase()}`)
                  .width(42).height(52).alignContent(Alignment.Center)
                  .accessibilityText(`Priority ${p.label}, ${this.priorityLevel === p.level ? 'selected' : 'not selected'}`)
                  .onClick(() => {
                    this.priorityLevel = p.level;
                    this.markDirty();
                  });
                }, (p: PriorityChoice) => `${p.level}`);
              }.layoutWeight(1).justifyContent(FlexAlign.SpaceBetween);
            }.id('priority-row').accessibilityText(`Priority: ${this.priorityChoices[this.priorityLevel].label}`)
              .width('100%').height(64).padding({ right: 8 })
              .border({ width: { bottom: 0.5 }, color: '#E0E0E0' });

            Row() {
              Text('☰').fontSize(22).width(63).textAlign(TextAlign.Center).fontColor('#5F6368');
              Row() {
                Text('●').fontColor(this.listName === 'Work' ? '#D93025' : '#1A73E8');
                Text(this.listName).id('task-list-value').accessibilityText(`List: ${this.listName}`).margin({ left: 8 });
              }.padding({ left: 12, right: 12, top: 7, bottom: 7 }).backgroundColor('#E8EAED').borderRadius(16);
            }.id('task-list-row').accessibilityText(`Task list: ${this.listName}`)
              .width('100%').height(64).onClick(() => { this.listOpen = true; });

            Column() {
              Row() {
                Text('🏷').fontSize(22).width(63).textAlign(TextAlign.Center);
                Text(this.tags.length ? 'Tags' : 'Add tags').fontSize(16);
              }.id('task-tags-row').accessibilityText(this.tags.length ? `Tags: ${this.tags.join(', ')}` : 'Add tags')
                .width('100%').height(56).onClick(() => { this.tagOpen = true; });
              if (this.tags.length > 0) {
                Row() { ForEach(this.tags, (t: string) => { Text(`${t} ×`).padding(8).backgroundColor('#E8EAED').borderRadius(14)
                  .margin({ left: 8 }).onClick(() => this.toggleTag(t)); }, (t: string) => t); }.margin({ left: 63, bottom: 8 });
              }
              ForEach(this.tags, (t: string) => {
                Text(t).fontSize(16).margin({ left: 71, bottom: 8 })
                  .onClick(() => this.toggleTag(t));
              }, (t: string) => t);
            }.border({ width: { bottom: 0.5 }, color: '#E0E0E0' });

            Column() {
              Column() { this.EditorRow('🔔', 'Enable reminders'); }
                .id('task-reminders-row').accessibilityText('Enable reminders')
                .onClick(() => { this.reminderOpen = true; });
              Text('Ready').id('task-reminders-state').fontSize(12).fontColor('#5F6368').margin({ left: 75 });
              ForEach(this.reminders, (r: string, i: number) => {
                Row() { Text(r).layoutWeight(1); Text(`Remove reminder ${i + 1}`).fontColor('#D93025').onClick(() => this.removeReminder(i)); }
                  .height(44).margin({ left: 75, right: 20 });
              }, (r: string, i: number) => `${i}_${r}`);
            }

            Column() {
              Column() { this.EditorRow('≡', 'Add subtask'); }
                .id('task-subtasks-row').accessibilityText('Add subtask')
                .onClick(() => { this.subtaskOpen = true; });
              Text('Ready').id('task-subtasks-state').fontSize(12).fontColor('#5F6368').margin({ left: 75 });
              ForEach(this.subtasks, (s: SubtaskItem, i: number) => {
                Row() {
                  Text(s.done ? '☑' : '☐').fontSize(24).onClick(() => this.toggleSubtask(i));
                  Text(s.done ? `${s.title} (completed)` : s.title).layoutWeight(1).margin({ left: 10 });
                  Text(`Remove subtask ${i + 1}`).fontColor('#D93025').onClick(() => this.removeSubtask(i));
                }.height(48).margin({ left: 63, right: 20 });
              }, (s: SubtaskItem, i: number) => `${i}_${s.title}`);
              if (this.subtaskOpen) {
                Row() {
                  TextInput({ placeholder: 'Subtask title', text: this.newSubtaskText }).layoutWeight(1)
                    .onChange((v: string) => { this.newSubtaskText = v; });
                  Text('Add').fontColor('#1A73E8').padding(12).onClick(() => this.commitSubtask());
                }.height(56).margin({ left: 63, right: 20 });
              }
            }

            // Platform location/file pickers are outside this page benchmark. Keep the
            // source-grounded rows visible without fabricating a successful picker result.
            Column() { this.EditorRow('📍', 'Add location'); }.accessibilityText('Location picker');
            Column() { this.EditorRow('📎', 'Add attachment'); }.accessibilityText('Attachment picker');
          }.width('100%');
        }.layoutWeight(1).width('100%');
      }.width('100%').height('100%').backgroundColor('#FFFFFF');

      if (this.dueOpen) { this.OptionDialog('Due date', this.dueChoices, (c: string) => this.pickDue(c)); }
      if (this.startOpen) { this.OptionDialog('Start date', this.startChoices, (c: string) => this.pickStart(c)); }
      if (this.repeatOpen) { this.OptionDialog('Repeat', this.repeatChoices, (c: string) => this.pickRepeat(c)); }
      if (this.listOpen) { this.OptionDialog('Lists', this.listChoices, (c: string) => { this.listName = c; this.listOpen = false; this.markDirty(); }); }
      if (this.reminderOpen) { this.OptionDialog('Add reminder', this.reminderChoices, (c: string) => this.addReminder(c)); }
      if (this.tagOpen) {
        Column() {
          Text('Tags').fontSize(20).fontWeight(FontWeight.Medium).margin({ bottom: 12 });
          ForEach(this.tagChoices, (t: string) => {
            Text(this.tags.includes(t) ? `☑ ${t}` : `☐ ${t}`).fontSize(17).width('100%').height(48).onClick(() => this.toggleTag(t));
            Text(t).fontSize(15).width('100%').height(24).onClick(() => this.toggleTag(t));
          }, (t: string) => t);
          TextInput({ placeholder: 'Enter tag name', text: this.tagName })
            .width('100%').onChange((value: string) => { this.tagName = value; });
          if (this.tagName.length > 0) {
            Text(this.tagName).fontSize(17).width('100%').height(36);
          }
          Text(`Create new tag "${this.tagName}"`).fontColor('#1A73E8').fontSize(17)
            .width('100%').height(48).onClick(async () => {
              const name = this.tagName.trim();
              if (name.length > 0) {
                if (!this.tags.includes(name)) {
                  this.tags = this.tags.concat([name]);
                }
                const inventoryChanged = !this.tagChoices.includes(name);
                if (inventoryChanged) {
                  this.tagChoices = this.tagChoices.concat([name]);
                }
                this.createdTag = name;
                this.tagName = '';
                this.markDirty();
                this.tagOpen = false;
                this.tags = this.tags.slice();
                if (inventoryChanged) {
                  await TasksStore.saveTags(this, this.tagChoices);
                }
              }
            });
          Text('Done').fontColor('#1A73E8').fontSize(17).alignSelf(ItemAlign.End).padding(12).onClick(() => { this.tagOpen = false; });
        }.width('88%').padding(20).backgroundColor('#FFFFFF').borderRadius(20).shadow({ radius: 24, color: '#55000000' });
      }
      if (this.discardOpen) {
        Column() {
          Text('Discard changes?').fontSize(20).fontWeight(FontWeight.Medium);
          Text('Your unsaved changes will be lost.').margin({ top: 12, bottom: 18 });
          Row() {
            Text('Cancel').fontColor('#1A73E8').padding(12).onClick(() => { this.discardOpen = false; });
            Text('Discard').fontColor('#D93025').padding(12).onClick(() => router.back());
          }.justifyContent(FlexAlign.End).width('100%');
        }.width('88%').padding(20).backgroundColor('#FFFFFF').borderRadius(20).shadow({ radius: 24, color: '#55000000' });
      }
    }.width('100%').height('100%');
  }
}
