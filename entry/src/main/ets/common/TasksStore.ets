// TasksStore — shared created-task list (Preferences). Index reads it; the
// TaskEditor appends a task on save (spec 场景一: persist + return to list).

import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

const STORE = 'tasks_store';

interface TasksData {
  titles: string[];
}

export class TasksStore {
  static async load(ctx: object): Promise<string[]> {
    const s = await preferences.getPreferences(getContext(ctx) as common.UIAbilityContext, { name: STORE });
    const j = await s.get('titles_json', '') as string;
    if (j.length > 0) {
      return (JSON.parse(j) as TasksData).titles;
    }
    return [];
  }

  static async add(ctx: object, title: string): Promise<void> {
    const cur = await TasksStore.load(ctx);
    cur.push(title);
    const s = await preferences.getPreferences(getContext(ctx) as common.UIAbilityContext, { name: STORE });
    const d: TasksData = { titles: cur };
    await s.put('titles_json', JSON.stringify(d));
    await s.flush();
  }
}
