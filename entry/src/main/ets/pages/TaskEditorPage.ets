// Page: TaskEditorPage

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { MockDataSource } from '../common/MockDataSource';

const TAG = 'TaskEditorPage';

interface PriorityChoice {
  level: number;       // 0 (none) .. 3 (high)
  ringColor: string;
  label: string;
}

interface TaskEditorFile {
  priorityChoices: PriorityChoice[];
}

@Entry
@Component
struct TaskEditorPage {
  @State private title: string = 'Review pull request';
  @State private description: string = 'Check changes in #1234 before merging';
  @State private dueDate: string = 'Tomorrow';
  @State private startDate: string = 'No start date';
  @State private repeatRule: string = 'Does not repeat';
  @State private listName: string = 'Inbox';
  @State private tagsText: string = 'Add tags';
  @State private subtaskText: string = 'Add subtask';
  @State private locationText: string = 'Add location';
  @State private attachmentText: string = 'Add attachment';
  @State private remindersEnabled: boolean = true;
  @State private priorityLevel: number = 2; // 0=none 1=low 2=medium(High in our mock) 3=highest
  @State private completed: boolean = false;

  @State private priorityChoices: PriorityChoice[] = [];

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string> | undefined;
    if (params && params.taskId) {
      hilog.info(0x0000, TAG, 'edit task %{public}s (TODO load)', params.taskId);
    }
    this.loadPriorityChoices();
  }

  private async loadPriorityChoices(): Promise<void> {
    try {
      const data = await MockDataSource.loadJson<TaskEditorFile>(this, 'mock_task_editor.json');
      this.priorityChoices = data.priorityChoices;
      hilog.info(0x0000, TAG, 'loaded %{public}d priority choices from rawfile', this.priorityChoices.length);
    } catch (e) {
      hilog.error(0x0000, TAG, 'load failed: %{public}s', String(e));
      this.priorityChoices = [];
    }
  }

  private onSaveClick(): void {
    hilog.info(0x0000, TAG, 'save task title=%{public}s due=%{public}s prio=%{public}d',
      this.title, this.dueDate, this.priorityLevel);
    router.back();
  }

  @Builder
  private TopBar() {
    Row() {
      // Floppy disk save icon, top-left (Android shows just this icon, no title)
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('💾')  // 💾 floppy
          .fontSize(20)
          .fontColor('#1F1F1F');
      }
      .width(44).height(44)
      .backgroundColor(Color.Transparent)
      .id('task-save').accessibilityText('Save')
      .margin({ left: 8 })
      .onClick(() => this.onSaveClick());

      Blank().layoutWeight(1)
        .onClick(() => console.info('TODO: collapse keyboard'));

      // Overflow menu icon
      Button({ type: ButtonType.Circle, stateEffect: true }) {
        Text('⋮').fontSize(22).fontColor('#1F1F1F');
      }
      .width(44).height(44)
      .backgroundColor(Color.Transparent)
      .accessibilityText('More options')
      .margin({ right: 8 })
      .onClick(() => console.info('TODO: open task editor overflow menu'));
    }
    .width('100%')
    .height(64)
    .alignItems(VerticalAlign.Center)
    .backgroundColor('#FFFFFF')
    .onClick(() => console.info('TODO: top bar tap'));
  }

  // Generic row: 63dp left icon column then text/control area starting ~80dp from left
  @Builder
  private Row_Title() {
    Row() {
      // Checkbox-style icon (square outline, like Android)
      Stack() {
        Column()
          .width(26).height(26)
          .border({ width: 2, color: '#1A73E8', radius: 4 })
          .backgroundColor(Color.Transparent);
      }
      .width(63).height(63)
      .alignContent(Alignment.Center)
      .onClick(() => {
        this.completed = !this.completed;
        console.info('TODO: toggle task completion');
      });

      TextInput({ placeholder: 'Task name', text: this.title }).id('task-title-input')
        .layoutWeight(1)
        .fontSize(17)
        .placeholderColor('#9AA0A6')
        .fontColor('#1F1F1F')
        .backgroundColor(Color.Transparent)
        .borderRadius(0)
        .padding({ left: 14, right: 16 })
        .onChange((v: string) => { this.title = v; })
        .onClick(() => console.info('TODO: focus task title editor'));
    }
    .width('100%').height(75)
    .alignItems(VerticalAlign.Center)
    .border({ width: { bottom: 0.5 }, color: '#E0E0E0' });
  }

  @Builder
  private GenericRow(icon: string, label: string, labelColor: string, sub?: string) {
    Row() {
      Text(icon)
        .fontSize(22).fontColor('#5F6368')
        .width(63).height(75)
        .textAlign(TextAlign.Center);

      Column() {
        Text(label)
          .fontSize(16)
          .fontColor(labelColor);
        if (sub !== undefined && sub.length > 0) {
          Text(sub)
            .fontSize(12)
            .fontColor('#D93025')
            .margin({ top: 2 });
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 14, right: 16 });
    }
    .width('100%').height(85)
    .alignItems(VerticalAlign.Center)
    .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
    .onClick(() => console.info(`TODO: open picker for ${label}`));
  }

  @Builder
  private Row_Priority() {
    Row() {
      Text('⚑')  // flag-like glyph
        .fontSize(22).fontColor('#5F6368')
        .width(63).height(85)
        .textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: open priority help'));

      Column() {
        Text('Priority')
          .fontSize(16)
          .fontColor('#1F1F1F');
        Text(this.priorityChoices.length > this.priorityLevel ? this.priorityChoices[this.priorityLevel].label : 'Medium')
          .id('task-priority-value')
          .fontSize(12)
          .fontColor('#5F6368');
      }
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 14, right: 8 })
      .onClick(() => console.info('TODO: open priority help'));

      Row() {
        ForEach(this.priorityChoices, (p: PriorityChoice) => {
          Stack() {
            // Outer ring
            Column()
              .width(28).height(28)
              .borderRadius(14)
              .border({ width: 2.5, color: p.ringColor })
              .backgroundColor(Color.Transparent);
            // Inner dot when selected
            if (this.priorityLevel === p.level) {
              Column()
                .width(14).height(14)
                .borderRadius(7)
                .backgroundColor(p.ringColor);
            }
          }
          .id(`priority-${p.label.toLowerCase()}`)
          .width(44).height(56)
          .alignContent(Alignment.Center)
          .onClick(() => { this.priorityLevel = p.level; });
        }, (p: PriorityChoice) => `prio_${p.level}`);
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
      .padding({ right: 8 });
    }
    .width('100%').height(85)
    .alignItems(VerticalAlign.Center)
    .border({ width: { bottom: 0.5 }, color: '#E0E0E0' });
  }

  @Builder
  private Row_DefaultList() {
    Row() {
      Text('☰')  // hamburger-list glyph
        .fontSize(22).fontColor('#5F6368')
        .width(63).height(85)
        .textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: open list picker'));

      // Chip-style list name
      Row() {
        Text('☰')
          .fontSize(13).fontColor('#5F6368').margin({ right: 6 });
        Text(this.listName).id('task-list-value')
          .fontSize(14).fontColor('#1F1F1F');
      }
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .backgroundColor('#E8EAED')
      .borderRadius(16)
      .margin({ left: 14 })
      .onClick(() => console.info('TODO: open list picker chip'));

      Blank().layoutWeight(1);
    }
    .width('100%').height(85)
    .alignItems(VerticalAlign.Center)
    .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
    .onClick(() => console.info('TODO: open default list picker'));
  }

  @Builder
  private Row_Description() {
    Row() {
      Text('☰')
        .fontSize(22).fontColor('#5F6368')
        .width(63).height(75)
        .textAlign(TextAlign.Center)
        .onClick(() => console.info('TODO: focus description'));

      TextArea({ placeholder: 'Description', text: this.description }).id('task-description-input')
        .layoutWeight(1)
        .fontSize(15)
        .placeholderColor('#9AA0A6')
        .fontColor('#1F1F1F')
        .backgroundColor(Color.Transparent)
        .borderRadius(0)
        .padding({ left: 14, right: 16, top: 8, bottom: 8 })
        .onChange((v: string) => { this.description = v; })
        .onClick(() => console.info('TODO: focus description editor'));
    }
    .width('100%').height(85)
    .alignItems(VerticalAlign.Center)
    .border({ width: { bottom: 0.5 }, color: '#E0E0E0' });
  }

  build() {
    Column() {
      this.TopBar();

      Scroll() {
        Column() {
          this.Row_Title();
          this.Row_Description();

          // Spacer / collapse keyboard target between title and content
          Row().width('100%').height(1)
            .onClick(() => console.info('TODO: collapse keyboard'));

          // Start date row
          Row() {
            Text('📋').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
            Text(this.startDate).id('task-start-value').fontSize(16).fontColor('#5F6368').layoutWeight(1).padding({ left: 14, right: 16 });
          }
          .width('100%').height(85).alignItems(VerticalAlign.Center)
          .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
          .onClick(() => console.info('TODO: open start date picker'));

          // Due date row
          Row() {
            Text('⏰').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
            Text(this.dueDate).id('task-due-value').fontSize(16).fontColor('#1F1F1F').layoutWeight(1).padding({ left: 14, right: 16 });
          }
          .width('100%').height(85).alignItems(VerticalAlign.Center)
          .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
          .onClick(() => console.info('TODO: open due date picker'));

          // Repeat row
          Row() {
            Text('↻').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
            Text(this.repeatRule).id('task-repeat-value').fontSize(16).fontColor('#5F6368').layoutWeight(1).padding({ left: 14, right: 16 });
          }
          .width('100%').height(85).alignItems(VerticalAlign.Center)
          .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
          .onClick(() => console.info('TODO: open repeat rule picker'));

          this.Row_Priority();
          this.Row_DefaultList();

          // Tags row
          Row() {
            Text('🏷').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
            Text(this.tagsText).id('task-tags-row').fontSize(16).fontColor('#5F6368').layoutWeight(1).padding({ left: 14, right: 16 });
          }
          .width('100%').height(85).alignItems(VerticalAlign.Center)
          .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
          .onClick(() => console.info('TODO: open tag picker'));

          // Subtask row
          Row() {
            Text('≡').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
            Text(this.subtaskText).id('task-subtasks-row').fontSize(16).fontColor('#5F6368').layoutWeight(1).padding({ left: 14, right: 16 });
            Text('Unavailable').id('task-subtasks-state').fontSize(12).fontColor('#D93025').padding({ right: 16 });
          }
          .width('100%').height(85).alignItems(VerticalAlign.Center)
          .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
          .onClick(() => console.info('TODO: add subtask'));

          // Reminders row
          Row() {
            Text('🔔').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
            Column() {
              Text('Enable reminders').id('task-reminders-row').fontSize(16).fontColor('#D93025');
              Text('Disabled').id('task-reminders-state').fontSize(12).fontColor('#D93025').margin({ top: 2 });
            }
            .layoutWeight(1).alignItems(HorizontalAlign.Start).padding({ left: 14, right: 16 });
          }
          .width('100%').height(85).alignItems(VerticalAlign.Center)
          .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
          .onClick(() => {
            this.remindersEnabled = !this.remindersEnabled;
            console.info('TODO: open reminder settings');
          });

          // Location row
          Row() {
            Text('📍').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
            Text(this.locationText).fontSize(16).fontColor('#5F6368').layoutWeight(1).padding({ left: 14, right: 16 });
          }
          .width('100%').height(85).alignItems(VerticalAlign.Center)
          .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
          .onClick(() => console.info('TODO: open location picker'));

          // Attachment row
          Row() {
            Text('📎').fontSize(22).fontColor('#5F6368').width(63).height(75).textAlign(TextAlign.Center);
            Text(this.attachmentText).fontSize(16).fontColor('#5F6368').layoutWeight(1).padding({ left: 14, right: 16 });
          }
          .width('100%').height(85).alignItems(VerticalAlign.Center)
          .border({ width: { bottom: 0.5 }, color: '#E0E0E0' })
          .onClick(() => console.info('TODO: open attachment picker'));
        }
        .width('100%');
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)
      .onClick(() => console.info('TODO: dismiss keyboard on scroll tap'));
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF');
  }
}
