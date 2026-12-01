<!--
  Servicio › Equipos — los equipos de todos los clientes (CustomerAssetsController#list): buscar por placas, serie,
  modelo o cliente y filtrar por tipo; cada renglón con su dueño, última lectura y la orden abierta (con su etapa).
  El cliente abre su ficha; la orden abre la orden. Ruta: tickets/equipment.
-->
<script>
import EquipmentTypesAPI from 'dashboard/api/equipmentTypes';
import WorkshopAPI from 'dashboard/api/workshop';

export default {
  name: 'EquipmentList',
  data() {
    return {
      q: '',
      typeId: '',
      types: [],
      workshop: null,
      items: [],
      total: 0,
      page: 1,
      perPage: 50,
      loading: true,
      timer: null,
    };
  },
  computed: {
    hasMore() {
      return this.items.length < this.total;
    },
  },
  watch: {
    q() {
      clearTimeout(this.timer);
      this.timer = setTimeout(() => this.load(), 300);
    },
    typeId() {
      this.load();
    },
  },
  async mounted() {
    try {
      const { data } = await EquipmentTypesAPI.list();
      this.types = data.equipment_types;
      this.workshop = data.workshop;
    } catch {
      this.types = [];
    }
    this.load();
  },
  beforeDestroy() {
    clearTimeout(this.timer);
  },
  methods: {
    t(key, params) {
      return this.$t(`WORKSHOP.LIST.${key}`, params);
    },
    async load(more = false) {
      this.loading = true;
      this.page = more ? this.page + 1 : 1;
      try {
        const { data } = await WorkshopAPI.equipment({
          q: this.q || undefined,
          equipment_type_id: this.typeId || undefined,
          page: this.page,
        });
        this.items = more
          ? [...this.items, ...data.customer_assets]
          : data.customer_assets;
        this.total = data.total;
        this.perPage = data.per_page;
      } finally {
        this.loading = false;
      }
    },
    reading(asset) {
      if (asset.meter_value === null || asset.meter_value === undefined)
        return '—';
      return `${asset.meter_value.toLocaleString('es-MX')} ${
        asset.meter_unit || ''
      }`;
    },
    detail(asset) {
      return [asset.equipment_type || asset.name, asset.brand, asset.model]
        .filter(Boolean)
        .join(' · ');
    },
  },
};
</script>

<template>
  <div
    class="flex flex-col flex-1 w-full h-full overflow-auto bg-slate-25 dark:bg-slate-900"
  >
    <header
      class="flex flex-wrap items-center justify-between gap-3 px-6 pt-5 pb-3"
    >
      <div>
        <h1 class="m-0 text-xl font-bold text-slate-800 dark:text-slate-100">
          {{ t('TITLE') }}
        </h1>
        <p class="m-0 text-sm text-slate-600 dark:text-slate-300">
          {{ t('SUBTITLE') }}
        </p>
      </div>
      <div class="flex flex-wrap items-center gap-2">
        <input
          v-model="q"
          type="search"
          class="!mb-0 w-64"
          :placeholder="t('SEARCH')"
        />
        <select v-if="types.length" v-model="typeId" class="!mb-0 w-44">
          <option value="">{{ t('ALL_TYPES') }}</option>
          <option v-for="type in types" :key="type.id" :value="type.id">
            {{ type.name }}
          </option>
        </select>
        <router-link
          v-if="workshop"
          :to="{ name: 'workshop_reception' }"
          class="button small"
        >
          {{ t('RECEIVE') }}
        </router-link>
      </div>
    </header>

    <div class="px-6 pb-8">
      <p
        v-if="!loading && !items.length"
        class="m-0 text-sm text-slate-500 dark:text-slate-400"
      >
        {{ t('EMPTY') }}
      </p>
      <table
        v-else
        class="w-full text-sm bg-white rounded-lg dark:bg-slate-800"
      >
        <thead>
          <tr class="text-xs text-left text-slate-500">
            <th class="px-3 py-2">{{ t('IDENTIFIER') }}</th>
            <th class="px-3 py-2">{{ t('EQUIPMENT') }}</th>
            <th class="px-3 py-2">{{ t('CUSTOMER') }}</th>
            <th class="px-3 py-2">{{ t('READING') }}</th>
            <th class="px-3 py-2">{{ t('OPEN_ORDER') }}</th>
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="asset in items"
            :key="asset.id"
            class="border-t border-slate-100 dark:border-slate-700"
          >
            <td class="px-3 py-2 font-mono font-semibold">
              {{ asset.identifier || asset.serial || '—' }}
            </td>
            <td class="px-3 py-2">{{ detail(asset) }}</td>
            <td class="px-3 py-2">
              <router-link
                :to="{
                  name: 'contact_profile_dashboard',
                  params: { contactId: asset.contact_id },
                }"
                class="text-woot-600"
              >
                {{ asset.contact_name }}
              </router-link>
            </td>
            <td class="px-3 py-2 tabular-nums">{{ reading(asset) }}</td>
            <td class="px-3 py-2">
              <router-link
                v-if="asset.open_order"
                :to="{
                  name: 'gestorTickets_detail',
                  params: { id: asset.open_order.id },
                }"
                class="text-woot-600"
              >
                {{ asset.open_order.folio }}
              </router-link>
              <span
                v-if="asset.open_order && asset.open_order.stage"
                class="text-xs text-slate-500"
              >
                · {{ asset.open_order.stage }}
              </span>
              <span v-if="!asset.open_order" class="text-slate-400">—</span>
            </td>
          </tr>
        </tbody>
      </table>
      <woot-button
        v-if="hasMore"
        class="mt-3"
        variant="smooth"
        size="small"
        :is-loading="loading"
        @click="load(true)"
      >
        {{ t('MORE') }}
      </woot-button>
    </div>
  </div>
</template>
