import { useAlert } from '@chapelure/ui/alerts/useAlert';
import type { MaterialData } from '@features/activities/models/material';
import { activityChoicesApi, materialsApi as materials } from '@features/catalogue-authoring/api/materials.api';
import { useCatalogueEditList } from '@features/catalogue-authoring/composables/useCatalogueEditList';
import { materialsFilter, renamedTo, type ActivityChoice, type MaterialCategoryFilter } from '@features/catalogue-authoring/models/catalogue.edit';
import { onMounted, ref, shallowRef } from 'vue';

/** What a row writes from a select, as it is picked. */
type MaterialChoice = 'category' | 'management' | 'activity';
import { useI18n } from 'vue-i18n';

/**
 * The materials tab, narrowed to one category, or to the materials with none, unless `category`
 * is `null`. Adding goes through the tab's modal; a row's name, category, management mode and
 * activity are written in place, as they change.
 */
export function useMaterialsEditList() {
    const category = ref<MaterialCategoryFilter>(null);

    /** What the catalogue holds, by id — what a refused write goes back to. */
    let saved = new Map<string, Pick<MaterialData, 'name' | MaterialChoice>>();

    const list = useCatalogueEditList<MaterialData>(
        materials,
        search => materialsFilter(search, category.value),
        items => { saved = new Map(items.map(({ id, name, category, management, activity }) => [id, { name, category, management, activity }])); },
    );

    const alert = useAlert();
    const { t } = useI18n();

    function rowOf(id: string): MaterialData | undefined {
        return list.paginated.value.items.find(material => material.id === id);
    }

    /** Switch category, back to the first page. */
    async function selectCategory(next: MaterialCategoryFilter) {
        category.value = next;
        list.paginated.value.options.page = 1;
        await list.refresh();
    }

    /**
     * Write a material's name, as its field is left, and set the row to the name the catalogue
     * then holds. A blank or unchanged field writes nothing and shows the saved name again; a
     * refusal — a name already taken — does the same, so the list never shows a name the
     * catalogue does not hold.
     *
     * @param typed what the row's field holds
     */
    async function renameMaterial(id: string, typed: string) {
        const row = rowOf(id);
        if (!row) return;

        const previous = saved.get(id)?.name ?? typed;
        const next = renamedTo(previous, typed);
        if (!next) {
            row.name = previous;
            return;
        }

        try {
            await materials.update(id, { name: next });
            row.name = next;
            saved.set(id, { category: row.category, management: row.management, activity: row.activity, ...saved.get(id), name: next });
        } catch {
            row.name = previous;
            alert.error(t('catalogue.materials.renameRefused'));
        }
    }

    /** The activities a material can be given to, by name. */
    const activities = shallowRef<ActivityChoice[]>([]);
    onMounted(async () => {
        const all = await activityChoicesApi.getAll();
        activities.value = all.sort((a, b) => a.name.localeCompare(b.name));
    });

    /**
     * Write one of a material's choices — its category, its management mode, or the activity it
     * is given to — `null`, or the empty activity, for none.
     * A refused write puts the saved one back. The row stays on the page even when it leaves the
     * category shown: the next search drops it.
     */
    async function changeChoice<K extends MaterialChoice>(id: string, field: K, next: MaterialData[K]) {
        const row = rowOf(id);
        if (!row) return;

        const previous = saved.get(id)?.[field] ?? null;
        row[field] = next;
        try {
            await materials.update(id, { [field]: next });
            saved.set(id, { name: row.name, category: row.category, management: row.management, activity: row.activity, ...saved.get(id), [field]: next });
        } catch {
            row[field] = previous as MaterialData[K];
            alert.error(t('validation.errors.default'));
        }
    }

    return { ...list, category, activities, selectCategory, renameMaterial, changeChoice };
}
