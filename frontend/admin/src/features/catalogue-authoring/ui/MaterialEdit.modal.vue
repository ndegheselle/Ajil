<script setup lang="ts">
import Field from '@chapelure/ui/forms/Field.vue';
import FieldError from '@chapelure/ui/forms/FieldError.vue';
import Modal from '@chapelure/ui/modals/Modal.vue';
import { useEditModal } from '@chapelure/ui/modals/useEditModal';
import { useModal, type IEditModal } from '@chapelure/ui/modals/useModal';
import { Button } from '@chapelure/ui/shadcn/button';
import { Input } from '@chapelure/ui/shadcn/input';
import { NativeSelect, NativeSelectOption } from '@chapelure/ui/shadcn/native-select';
import { MATERIAL_CATEGORIES, MATERIAL_MANAGEMENTS, type MaterialData } from '@features/activities/models/material';
import { materialsApi } from '@features/catalogue-authoring/api/materials.api';
import { CheckIcon, XIcon } from 'lucide-vue-next';

// Writes as it confirms, as the other catalogue modals do: the catalogue's refusal of a name it
// already has then shows under the field, where the author can change it.
const controller = useModal<MaterialData>();
const { show, confirm, cancel, isLoading, data: material, errors } = useEditModal(controller, materialsApi);

defineExpose<IEditModal<MaterialData>>({ show });
</script>

<template>
    <Modal :controller>
        <template #title>
            {{ $t('catalogue.materials.new') }}
        </template>
        <div class="grid grid-cols-1 md:grid-cols-4 gap-4">
            <Field label="catalogue.fields.name" class="md:col-span-2" :error="errors.get('name')">
                <Input type="text" :aria-invalid="!!errors.get('name') || undefined"
                    v-model="material.name" />
            </Field>
            <Field label="catalogue.materials.fields.category" :error="errors.get('category')">
                <NativeSelect class="w-full" v-model="material.category">
                    <NativeSelectOption :value="null">{{ $t('catalogue.materials.uncategorised') }}</NativeSelectOption>
                    <NativeSelectOption v-for="category in MATERIAL_CATEGORIES" :key="category" :value="category">
                        {{ $t(`catalogue.materials.category.${category}`) }}
                    </NativeSelectOption>
                </NativeSelect>
            </Field>
            <Field label="catalogue.materials.fields.management" :error="errors.get('management')">
                <NativeSelect class="w-full" v-model="material.management">
                    <NativeSelectOption :value="null">{{ $t('catalogue.materials.noManagement') }}</NativeSelectOption>
                    <NativeSelectOption v-for="management in MATERIAL_MANAGEMENTS" :key="management" :value="management">
                        {{ $t(`catalogue.materials.management.${management}`) }}
                    </NativeSelectOption>
                </NativeSelect>
            </Field>
        </div>
        <FieldError :error="errors.global.value" />
        <template #actions>
            <Button variant="outline" @click="cancel">
                <XIcon />
                {{ $t('actions.cancel') }}
            </Button>
            <Button :disabled="isLoading" @click="confirm">
                <CheckIcon />
                {{ $t('actions.save') }}
            </Button>
        </template>
    </Modal>
</template>
