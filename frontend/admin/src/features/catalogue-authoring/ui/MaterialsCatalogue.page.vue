<script setup lang="ts">
import { Input } from '@chapelure/ui/shadcn/input';
import { NativeSelect, NativeSelectOption } from '@chapelure/ui/shadcn/native-select';
import { MATERIAL_CATEGORIES } from '@features/activities/models/material';
import CatalogueTab from '@features/catalogue-authoring/ui/CatalogueTab.vue';
import MaterialEditModal from '@features/catalogue-authoring/ui/MaterialEdit.modal.vue';
import { useMaterialsEditList } from '@features/catalogue-authoring/composables/useMaterialsEditList';
import { ALL_CATEGORIES, categoryFilterOf, categoryOf, newMaterial, UNCATEGORISED } from '@features/catalogue-authoring/models/catalogue.edit';
import { useTemplateRef } from 'vue';

const {
    paginated,
    search,
    category,
    refresh,
    selectCategory,
    renameMaterial,
    changeCategory,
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
                          @change="changeCategory(item.id, categoryOf(($event.target as HTMLSelectElement).value))">
                <NativeSelectOption :value="UNCATEGORISED">{{ $t('catalogue.materials.uncategorised') }}</NativeSelectOption>
                <NativeSelectOption v-for="value in MATERIAL_CATEGORIES" :key="value" :value="value">
                    {{ $t(`catalogue.materials.category.${value}`) }}
                </NativeSelectOption>
            </NativeSelect>
        </template>
    </CatalogueTab>

    <MaterialEditModal ref="modal" />
</template>
