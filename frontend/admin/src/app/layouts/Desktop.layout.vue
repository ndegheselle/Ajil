<script setup lang="ts">
import AlertsContainer from '@chapelure/ui/alerts/AlertsContainer.vue';
import { useNavbar } from '@chapelure/ui/layout/useNavbar';
import ConfirmationModal from '@chapelure/ui/modals/ConfirmationModal.vue';
import { Avatar, AvatarFallback, AvatarImage } from '@chapelure/ui/shadcn/avatar';
import { Button } from '@chapelure/ui/shadcn/button';
import { SidebarInset, SidebarProvider, SidebarTrigger } from '@chapelure/ui/shadcn/sidebar';
import AppSidebar from '@/app/layouts/AppSidebar.vue';
import { routesNames as usersRoutesNames } from '@features/user/routes';
import { UserIcon } from 'lucide-vue-next';
import { ref } from 'vue';

// On a wide screen the sidebar is always shown, as icons, and the trigger widens it to show the
// labels. On a phone it is hidden, and the trigger opens it over the page: shadcn keeps that
// state apart, so only its own trigger reaches it.
const isDrawerOpen = ref(false);
const { title } = useNavbar();
</script>

<template>
    <SidebarProvider v-model:open="isDrawerOpen">
        <AppSidebar />

        <SidebarInset class="min-w-0">
            <header class="flex h-12 shrink-0 items-center gap-2 border-b px-2">
                <SidebarTrigger class="size-9" :aria-label="$t('sidebar.toggle')" />
                <span v-if="title" class="truncate text-lg font-medium">{{ title }}</span>

                <div class="ms-auto flex gap-1">
                    <Button variant="ghost" size="icon" class="rounded-full" as-child>
                        <RouterLink :to="{ name: usersRoutesNames.settings }">
                            <Avatar class="size-8">
                                <AvatarImage src="https://placeholder.pagebee.io/api/plain/32/32" alt="" />
                                <AvatarFallback><UserIcon /></AvatarFallback>
                            </Avatar>
                        </RouterLink>
                    </Button>
                </div>
            </header>

            <main class="relative flex flex-1 overflow-x-clip">
                <RouterView />
            </main>
        </SidebarInset>
    </SidebarProvider>

    <ConfirmationModal />
    <AlertsContainer />
</template>
