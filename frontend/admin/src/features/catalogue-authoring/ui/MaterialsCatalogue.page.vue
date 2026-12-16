<script setup lang="ts">
import { Input } from '@chapelure/ui/shadcn/input';
import { NativeSelect, NativeSelectOption } from '@chapelure/ui/shadcn/native-select';
import { MATERIAL_CATEGORIES, MATERIAL_MANAGEMENTS } from '@features/activities/models/material';
import CatalogueTab from '@features/catalogue-authoring/ui/CatalogueTab.vue';
import MaterialEditModal from '@features/catalogue-authoring/ui/MaterialEdit.modal.vue';
import { useMaterialsEditList } from '@features/catalogue-authoring/composables/useMaterialsEditList';
import { ALL_CATEGORIES, categoryFilterOf, choiceOf, newMaterial, UNCATEGORISED } from '@features/catalogue-authoring/models/catalogue.edit';
import { useTemplateRef } from 'vue';

const {
    paginated,
    search,
    category,
    activities,
    refresh,
    selectCategory,
    renameMaterial,
    changeChoice,
    remove,
} = useMaterialsEditList();

const modal = useTemplateRef('modal');

async function add() {
    if (await modal.value?.show(newMaterial(category.value)))
        await refresh();
}
</script>

<template>
    <CatalogueTab v-model:paginated="paginated"
                  v-model:search="search"
                  add-label="catalogue.materials.new"
                  remove-warning="catalogue.materials.removeWarning"
                  @refresh="refresh"
                  @add="add"
                  @remove="remove">
        <template #toolbar>
            <NativeSelect :aria-label="$t('catalogue.materials.fields.category')"
                          :model-value="category ?? ALL_CATEGORIES"
                          @change="selectCategory(categoryFilterOf(($event.target as HTMLSelectElement).value))">
                <NativeSelectOption :value="ALL_CATEGORIES">{{ $t('catalogue.materials.allCategories') }}</NativeSelectOption>
                <NativeSelectOption v-for="value in MATERIAL_CATEGORIES" :key="value" :value="value">
                    {{ $t(`catalogue.materials.category.${value}`) }}
                </NativeSelectOption>
                <NativeSelectOption :value="UNCATEGORISED">{{ $t('catalogue.materials.uncategorised') }}</NativeSelectOption>
            </NativeSelect>
        </template>

        <template #default="{ item }">
            <div><img class="size-10 rounded-md"
                     src="https://placeholder.pagebee.io/api/plain/64/64" /></div>
            <!-- Reads as text until focused: a name is renamed in place. -->
            <Input type="text"
                   class="flex-1 border-transparent bg-transparent shadow-none dark:bg-transparent"
                   :aria-label="$t('catalogue.materials.name')"
                   v-model="item.name"
                   @change="() => renameMaterial(item.id, item.name)" />
            <NativeSelect class="w-48"
                          :aria-label="$t('catalogue.materials.fields.category')"
                          :model-value="item.category ?? UNCATEGORISED"
                          @change="changeChoice(item.id, 'category', choiceOf(($event.target as HTMLSelectElement).value))">
                <NativeSelectOption :value="UNCATEGORISED">{{ $t('catalogue.materials.uncategorised') }}</NativeSelectOption>
                <NativeSelectOption v-for="value in MATERIAL_CATEGORIES" :key="value" :value="value">
                    {{ $t(`catalogue.materials.category.${value}`) }}
                </NativeSelectOption>
            </NativeSelect>
            <NativeSelect class="w-52"
                          :aria-label="$t('catalogue.materials.fields.management')"
                          :model-value="item.management ?? ''"
                          @change="changeChoice(item.id, 'management', choiceOf(($event.target as HTMLSelectElement).value))">
                <NativeSelectOption value="">{{ $t('catalogue.materials.noManagement') }}</NativeSelectOption>
                <NativeSelectOption v-for="value in MATERIAL_MANAGEMENTS" :key="value" :value="value">
                    {{ $t(`catalogue.materials.management.${value}`) }}
                </NativeSelectOption>
            </NativeSelect>
            <!-- A material given to one activity is offered to that activity only. -->
            <NativeSelect class="w-56"
                          :aria-label="$t('catalogue.materials.fields.activity')"
                          :model-value="item.activity"
                          @change="changeChoice(item.id, 'activity', ($event.target as HTMLSelectElement).value)">
                <NativeSelectOption value="">{{ $t('catalogue.materials.common') }}</NativeSelectOption>
                <NativeSelectOption v-for="activity in activities" :key="activity.id" :value="activity.id">
                    {{ activity.name }}
                </NativeSelectOption>
            </NativeSelect>
        </template>
    </CatalogueTab>

    <MaterialEditModal ref="modal" />
</template>
