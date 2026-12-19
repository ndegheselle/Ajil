<script setup lang="ts">
import Field from '@chapelure/ui/forms/Field.vue';
import FieldError from '@chapelure/ui/forms/FieldError.vue';
import TextEditor from '@chapelure/ui/forms/TextEditor.vue';
import TagSelect from '@chapelure/ui/inputs/TagSelect.vue';
import Modal from '@chapelure/ui/modals/Modal.vue';
import { useDraftModal } from '@chapelure/ui/modals/useDraftModal';
import { useModal, type IEditModal } from '@chapelure/ui/modals/useModal';
import { Button } from '@chapelure/ui/shadcn/button';
import { ButtonGroup } from '@chapelure/ui/shadcn/button-group';
import { Input } from '@chapelure/ui/shadcn/input';
import { InputGroup, InputGroupAddon, InputGroupButton, InputGroupInput } from '@chapelure/ui/shadcn/input-group';
import { NativeSelect, NativeSelectOption } from '@chapelure/ui/shadcn/native-select';
import { Textarea } from '@chapelure/ui/shadcn/textarea';
import type { ActivityMaterialData } from '@features/activities/models/material';
import type { ActivityWorkshopData } from '@features/activities/models/workshop';
import { StepKind, type ActivityStepData, type ActivityTipData } from '@features/activities/models/step';
import ResourcesSelection from '@features/activities-authoring/ui/ResourcesSelection.vue';
import { joinDuration, splitDuration } from '@features/activities-authoring/models/step.edit';
import { CheckIcon, PlusIcon, TrashIcon, XIcon } from 'lucide-vue-next';
import { computed } from 'vue';

/**
 * The activity's materials and stations, which a step recalls rather than owns, and the
 * catalogue of tips it may link.
 */
const { materials = [], workshops = [], tips = [] } = defineProps<{
    materials?: ActivityMaterialData[];
    workshops?: ActivityWorkshopData[];
    tips?: ActivityTipData[];
}>();

// Writes nothing: confirming hands the edited copy back, and the activity's save writes it with
// its files. A new step and an existing one open the same way.
const controller = useModal<ActivityStepData>();
const { show, confirm, cancel, data: step, errors } = useDraftModal(controller);

const kinds = Object.values(StepKind);

const hours = computed({
    get: () => splitDuration(step.value.duration).hours,
    set: (value: number | string) => { step.value.duration = joinDuration(value, minutes.value); },
});
const minutes = computed({
    get: () => splitDuration(step.value.duration).minutes,
    set: (value: number | string) => { step.value.duration = joinDuration(hours.value, value); },
});

defineExpose<IEditModal<ActivityStepData>>({ show });
</script>

<template>
    <Modal :controller>
        <template #title>
            {{ $t('actions.update') }}
        </template>
        <div class="flex flex-col gap-4">
            <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                <Field label="activities.steps.fields.kind" class="md:col-span-2" :error="errors.get('kind')">
                    <NativeSelect class="w-full" v-model="step.kind">
                        <NativeSelectOption v-for="value in kinds" :key="value" :value="value">
                            {{ $t(`activities.steps.kind.${value}`) }}
                        </NativeSelectOption>
                    </NativeSelect>
                </Field>
                <Field label="activities.steps.fields.duration" :error="errors.get('duration')">
                    <ButtonGroup class="w-full">
                        <InputGroup>
                            <InputGroupInput type="number" min="0" v-model.number="hours" />
                            <InputGroupAddon align="inline-end">{{ $t('activities.authoring.steps.hours') }}</InputGroupAddon>
                        </InputGroup>
                        <InputGroup>
                            <InputGroupInput type="number" min="0" max="59" v-model.number="minutes" />
                            <InputGroupAddon align="inline-end">{{ $t('activities.authoring.steps.minutes') }}</InputGroupAddon>
                        </InputGroup>
                    </ButtonGroup>
                </Field>
            </div>
            <!-- The other kinds are named after their kind: confirming drops a title typed before the kind changed. -->
            <Field v-if="step.kind === StepKind.CUSTOM" label="activities.steps.fields.title" :error="errors.get('title')">
                <Input type="text" v-model="step.title" />
            </Field>
            <Field label="activities.steps.fields.description" :error="errors.get('description')">
                <TextEditor v-model="step.description" class="min-h-32" />
            </Field>
            <!-- A row left blank is dropped when the activity is saved. -->
            <Field label="activities.steps.fields.actions" :error="errors.get('actions')">
                <InputGroup v-for="(_, index) in step.actions" :key="index">
                    <InputGroupAddon class="tabular-nums">{{ index + 1 }}.</InputGroupAddon>
                    <InputGroupInput type="text" v-model="step.actions[index]" />
                    <InputGroupAddon align="inline-end">
                        <InputGroupButton size="icon-xs" :aria-label="$t('activities.authoring.steps.removeAction')"
                                          @click="step.actions = step.actions.filter((_, i) => i !== index)">
                            <TrashIcon />
                        </InputGroupButton>
                    </InputGroupAddon>
                </InputGroup>
                <Button variant="outline" size="sm" class="w-fit" @click="step.actions = [...step.actions, '']">
                    <PlusIcon />
                    {{ $t('activities.authoring.steps.addAction') }}
                </Button>
            </Field>
            <Field label="activities.steps.fields.visualBrief" :error="errors.get('visual_brief')">
                <Textarea v-model="step.visual_brief" />
            </Field>
            <img v-if="step.visualUrl" :src="step.visualUrl" alt="" class="max-h-48 w-fit rounded-md" />
            <Field label="activities.tips.title">
                <TagSelect :items="tips" displayKey="name" keyBy="id" v-model="step.tips" />
            </Field>
            <Field label="activities.steps.fields.advice" :error="errors.get('advice')">
                <TextEditor v-model="step.advice" class="min-h-24" />
            </Field>
            <Field label="activities.steps.fields.workshops">
                <TagSelect :items="workshops" displayKey="name" keyBy="id" v-model="step.workshops" />
            </Field>
            <Field label="activities.steps.fields.materials.title">
                <TagSelect :items="materials" displayKey="name" keyBy="id" v-model="step.materials" />
            </Field>
            <Field label="activities.steps.fields.resources.title">
                <ResourcesSelection v-model="step.resources" :owner="{ step: step.id }" />
            </Field>
        </div>
        <FieldError :error="errors.global.value" />
        <template #actions>
            <Button variant="outline" @click="cancel">
                <XIcon />
                {{ $t('actions.cancel') }}
            </Button>
            <Button @click="confirm">
                <CheckIcon />
                {{ $t('actions.confirm') }}
            </Button>
        </template>
    </Modal>
</template>
