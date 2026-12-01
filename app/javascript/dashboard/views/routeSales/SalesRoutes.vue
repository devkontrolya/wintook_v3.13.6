<!--
  Catálogos › Rutas (Venta en ruta y reparto): cada ruta con su vendedor, los días que se recorre y sus clientes en
  orden (se agregan con el buscador y se ordenan con las flechas).
-->
<script>
import { useAlert } from 'dashboard/composables';
import RouteSalesAPI from 'dashboard/api/routeSales';
import ContactAPI from 'dashboard/api/contacts';
import { WEEKDAYS } from './helpers';

const T = 'ROUTE_SALES.ROUTES';

export default {
  name: 'SalesRoutes',
  data() {
    return {
      routes: [],
      sellers: [],
      editing: null,
      query: '',
      results: [],
      weekdays: WEEKDAYS,
    };
  },
  mounted() {
    this.load();
  },
  methods: {
    t(key, params) {
      return this.$t(`${T}.${key}`, params);
    },
    async load() {
      const { data } = await RouteSalesAPI.routes();
      this.routes = data.routes;
      this.sellers = data.sellers;
    },
    start(route) {
      this.editing = route
        ? {
            ...route,
            weekdays: [...route.weekdays],
            stops: route.stops.map(s => ({ ...s })),
          }
        : { name: '', user_id: '', weekdays: [], stops: [], active: true };
      this.results = [];
      this.query = '';
    },
    toggleDay(day) {
      const list = this.editing.weekdays;
      this.editing.weekdays = list.includes(day)
        ? list.filter(d => d !== day)
        : [...list, day];
    },
    async search() {
      if (this.query.trim().length < 2) return;
      const { data } = await ContactAPI.search(this.query.trim());
      this.results = (data.payload || []).slice(0, 8);
    },
    addStop(contact) {
      if (!this.editing.stops.some(s => s.contact_id === contact.id))
        this.editing.stops.push({ contact_id: contact.id, name: contact.name });
      this.results = [];
      this.query = '';
    },
    move(index, delta) {
      const stops = [...this.editing.stops];
      const [item] = stops.splice(index, 1);
      stops.splice(index + delta, 0, item);
      this.editing.stops = stops;
    },
    async save() {
      const e = this.editing;
      try {
        await RouteSalesAPI.saveRoute({
          id: e.id,
          name: e.name,
          user_id: e.user_id || null,
          weekdays: e.weekdays,
          active: e.active,
          contact_ids: e.stops.map(s => s.contact_id),
        });
        this.editing = null;
        this.load();
      } catch (err) {
        useAlert(err.response?.data?.error || this.t('ERROR'));
      }
    },
    async remove(route) {
      await RouteSalesAPI.deleteRoute(route.id);
      this.load();
    },
    dayLabel(day) {
      return this.t(`DAYS.${day}`);
    },
  },
};
</script>

<template>
  <div class="flex flex-col w-full h-full p-6 overflow-y-auto">
    <div class="flex flex-col w-full max-w-5xl gap-4 mx-auto">
      <header class="flex items-end justify-between gap-3">
        <div>
          <h1
            class="m-0 text-xl font-semibold text-slate-900 dark:text-slate-25"
          >
            {{ t('TITLE') }}
          </h1>
          <p class="m-0 mt-1 text-sm text-slate-500">{{ t('SUBTITLE') }}</p>
        </div>
        <woot-button v-if="!editing" size="small" icon="add" @click="start()">
          {{ t('NEW') }}
        </woot-button>
      </header>

      <form
        v-if="editing"
        class="flex flex-col gap-3 p-4 bg-white border rounded-lg dark:bg-slate-800 border-slate-100"
        @submit.prevent="save"
      >
        <div class="grid gap-2 sm:grid-cols-2">
          <input
            v-model="editing.name"
            type="text"
            class="!mb-0"
            :placeholder="t('NAME')"
          />
          <select v-model="editing.user_id" class="!mb-0">
            <option value="">{{ t('NO_SELLER') }}</option>
            <option v-for="s in sellers" :key="s.id" :value="s.id">
              {{ s.name }}
            </option>
          </select>
        </div>
        <div class="flex flex-wrap gap-1">
          <button
            v-for="day in weekdays"
            :key="day"
            type="button"
            class="px-2 py-1 text-xs border rounded-full"
            :class="
              editing.weekdays.includes(day)
                ? 'bg-woot-500 text-white border-woot-500'
                : 'border-slate-200 text-slate-600'
            "
            @click="toggleDay(day)"
          >
            {{ dayLabel(day) }}
          </button>
        </div>
        <div class="flex gap-2">
          <input
            v-model="query"
            type="search"
            class="!mb-0 flex-1"
            :placeholder="t('SEARCH_CLIENT')"
            @keyup.enter.prevent="search"
          />
          <woot-button
            type="button"
            size="small"
            variant="smooth"
            @click="search"
          >
            {{ t('SEARCH') }}
          </woot-button>
        </div>
        <div v-if="results.length" class="flex flex-wrap gap-1">
          <button
            v-for="c in results"
            :key="c.id"
            type="button"
            class="px-2 py-1 text-xs border rounded border-woot-200 text-woot-700"
            @click="addStop(c)"
          >
            {{ c.name }}
          </button>
        </div>
        <ol class="flex flex-col gap-1 pl-5 m-0 text-sm">
          <li v-for="(s, i) in editing.stops" :key="s.contact_id">
            <span class="inline-flex items-center gap-2">
              {{ s.name }}
              <button
                type="button"
                class="text-xs text-slate-500"
                :disabled="i === 0"
                @click="move(i, -1)"
              >
                <fluent-icon icon="chevron-up" size="12" />
              </button>
              <button
                type="button"
                class="text-xs text-slate-500"
                :disabled="i === editing.stops.length - 1"
                @click="move(i, 1)"
              >
                <fluent-icon icon="chevron-down" size="12" />
              </button>
              <button
                type="button"
                class="text-xs text-red-600"
                @click="editing.stops.splice(i, 1)"
              >
                <fluent-icon icon="dismiss" size="12" />
              </button>
            </span>
          </li>
        </ol>
        <div class="flex justify-end gap-2">
          <woot-button
            type="button"
            size="small"
            variant="clear"
            color-scheme="secondary"
            @click="editing = null"
          >
            {{ t('CANCEL') }}
          </woot-button>
          <woot-button type="submit" size="small">{{ t('SAVE') }}</woot-button>
        </div>
      </form>

      <div
        v-for="route in routes"
        :key="route.id"
        class="flex flex-wrap items-center gap-3 px-4 py-3 text-sm bg-white rounded-lg dark:bg-slate-800"
      >
        <span class="font-semibold">{{ route.name }}</span>
        <span class="text-slate-500">{{ route.seller || t('NO_SELLER') }}</span>
        <span class="flex-1 text-xs text-slate-500">
          {{ route.weekdays.map(dayLabel).join(', ') }} ·
          {{ t('CLIENTS', { n: route.stops.length }) }}
        </span>
        <woot-button
          size="tiny"
          variant="smooth"
          icon="edit"
          @click="start(route)"
        />
        <woot-button
          size="tiny"
          variant="clear"
          color-scheme="alert"
          icon="delete"
          @click="remove(route)"
        />
      </div>
      <p v-if="!routes.length && !editing" class="m-0 text-sm text-slate-500">
        {{ t('EMPTY') }}
      </p>
    </div>
  </div>
</template>
