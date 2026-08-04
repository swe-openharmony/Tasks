import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

const STORE = 'tasks_store';
const RECORDS_KEY = 'records_json';
const TAGS_KEY = 'tags_json';

export interface PersistedSubtask {
  title: string;
  done: boolean;
}

export interface TaskRecord {
  id: string;
  title: string;
  description: string;
  dueDate: string;
  startDate: string;
  repeatRule: string;
  listName: string;
  tags: string[];
  reminders: string[];
  subtasks: PersistedSubtask[];
  priorityLevel: number;
  completed: boolean;
  locationRequested: boolean;
  attachmentRequested: boolean;
}

interface TasksData {
  records: TaskRecord[];
}

export class TasksStore {
  private static async prefs(ctx: object): Promise<preferences.Preferences> {
    return await preferences.getPreferences(getContext(ctx) as common.UIAbilityContext, { name: STORE });
  }

  static async load(ctx: object): Promise<TaskRecord[]> {
    const store = await TasksStore.prefs(ctx);
    const json = await store.get(RECORDS_KEY, '') as string;
    if (json.length === 0) {
      return [];
    }
    const data = JSON.parse(json) as TasksData;
    return data.records;
  }

  static async find(ctx: object, id: string): Promise<TaskRecord | null> {
    const records = await TasksStore.load(ctx);
    for (const record of records) {
      if (record.id === id) {
        return record;
      }
    }
    return null;
  }

  static async loadTags(ctx: object): Promise<string[]> {
    const store = await TasksStore.prefs(ctx);
    const json = await store.get(TAGS_KEY, '') as string;
    return json.length === 0 ? [] : JSON.parse(json) as string[];
  }

  static async saveTags(ctx: object, tags: string[]): Promise<void> {
    const store = await TasksStore.prefs(ctx);
    await store.put(TAGS_KEY, JSON.stringify(tags));
    await store.flush();
  }

  static async upsert(ctx: object, record: TaskRecord): Promise<void> {
    const records = await TasksStore.load(ctx);
    const next: TaskRecord[] = [];
    let replaced = false;
    for (const current of records) {
      if (current.id === record.id) {
        next.push(record);
        replaced = true;
      } else {
        next.push(current);
      }
    }
    if (!replaced) {
      next.push(record);
    }
    const data: TasksData = { records: next };
    const store = await TasksStore.prefs(ctx);
    await store.put(RECORDS_KEY, JSON.stringify(data));
    await store.flush();
  }
}
