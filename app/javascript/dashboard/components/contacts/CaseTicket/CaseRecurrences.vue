<!--
  Caso › Pendientes › Tareas — recuadro «Se repiten»: las tareas que se repiten de este caso (de quien sea), con cada
  cuánto, la próxima fecha y el responsable; quien la programó, su responsable o quien ve todo la pausa, la reanuda o
  la termina. Antes el caso solo mostraba la tarea cuando ya tocaba, y parecía que no se había guardado.
  Expone load() para que TicketTasks lo recargue al crear una. Emite `loaded` con la lista (para el 🔁 de la tabla).
-->
<script>
import { useAlert } from 'dashboard/composables';
import TaskRecurrencesAPI from 'dashboard/api/taskRecurrences';
import { describeRecurrence } from 'dashboard/components/recurrence/recurrence';
import { formatDueDay } from 'dashboard/helper/taskDue';

export default {
  name: 'CaseRecurrences',
  props: {
    ticketId: { type: [Number, String], required: true },
  },
  emits: ['loaded'],
  data() {
    return { items: [], seeAll: false, busyId: null };
  },
  mounted() {
    this.load();
  },
  methods: {
    async load() {
      try {
        const { data } = await TaskRecurrencesAPI.list({
          case_ticket_id: this.ticketId,
        });
        this.items = data.task_recurrences || [];
        this.seeAll = !!data.see_all;
      } catch {
        this.items = [];
      }
      this.$emit('loaded', this.items);
    },
    when(rec) {
      return describeRecurrence(rec, this);
    },
    next(rec) {
      return rec.next_on ? formatDueDay(rec.next_on) : '—';
    },
    canChange(rec) {
      return rec.mine || this.seeAll;
    },
    async setStatus(rec, status) {
      this.busyId = rec.id;
      try {
        await TaskRecurrencesAPI.updateRecurrence(rec.id, { status });
        await this.load();
      } catch {
        useAlert(this.$t('CASE_TICKETS.TASKS.RECURRING.ERROR'));
      } finally {
        this.busyId = null;
      }
    },
    async end(rec) {
      if (
        // eslint-disable-next-line no-alert
        !window.confirm(
          this.$t('CASE_TICKETS.TASKS.RECURRING.END_CONFIRM', {
            title: rec.title,
          })
        )
      )
        return;
      this.busyId = rec.id;
      try {
        await TaskRecurrencesAPI.end(rec.id);
        await this.load();
      } catch {
        useAlert(this.$t('CASE_TICKETS.TASKS.RECURRING.ERROR'));
      } finally {
        this.busyId = null;
      }
    },
  },
};
</script>

<template>
  <div>
    <section
      v-if="items.length"
      class="p-3 mb-3 border rounded-lg border-slate-100 dark:border-slate-700 bg-slate-25 dark:bg-slate-800/40"
      data-test="case-recurrences"
    >
      <h3
        class="flex items-center gap-1.5 m-0 mb-2 text-sm font-semibold text-slate-800 dark:text-slate-100"
      >
        <fluent-icon icon="arrow-clockwise" size="16" class="text-woot-500" />
        {{ $t('CASE_TICKETS.TASKS.RECURRING.TITLE') }}
      </h3>
      <ul class="flex flex-col gap-1 p-0 m-0 list-none">
        <li
          v-for="rec in items"
          :key="rec.id"
          class="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm"
        >
          <span class="font-medium text-slate-800 dark:text-slate-100">
            {{ rec.title }}
          </span>
          <span class="text-slate-600 dark:text-slate-300">{{
            when(rec)
          }}</span>
          <span class="text-xs text-slate-500 dark:text-slate-400">
            {{
              rec.status === 'paused'
                ? $t('CASE_TICKETS.TASKS.RECURRING.PAUSED')
                : $t('CASE_TICKETS.TASKS.RECURRING.NEXT', { date: next(rec) })
            }}
            ·
            {{ rec.assignee ? rec.assignee.name : '—' }}
          </span>
          <span v-if="canChange(rec)" class="flex gap-2 ml-auto">
            <button
              type="button"
              class="p-0 text-xs text-woot-600 dark:text-woot-300 hover:underline"
              :disabled="busyId === rec.id"
              @click="
                setStatus(rec, rec.status === 'paused' ? 'active' : 'paused')
              "
            >
              {{
                rec.status === 'paused'
                  ? $t('CASE_TICKETS.TASKS.RECURRING.RESUME')
                  : $t('CASE_TICKETS.TASKS.RECURRING.PAUSE')
              }}
            </button>
            <button
              type="button"
              class="p-0 text-xs text-red-600 hover:underline"
              :disabled="busyId === rec.id"
              @click="end(rec)"
            >
              {{ $t('CASE_TICKETS.TASKS.RECURRING.END') }}
            </button>
          </span>
        </li>
      </ul>
    </section>
  </div>
</template>
