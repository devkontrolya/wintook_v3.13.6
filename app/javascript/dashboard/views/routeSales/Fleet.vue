<!--
  Catálogos › Flotilla (Venta en ruta y reparto). Camiones: equipos de tu empresa cuyo tipo es «Vehículo de reparto»
  (Catálogos › Tipos de equipo), con su chofer habitual. Choferes: contactos de tu empresa (Uso interno) con puesto
  chofer. No es un catálogo aparte: el taller interno y los viáticos usan los mismos camiones.
-->
<script>
import { useAlert } from 'dashboard/composables';
import RouteSalesAPI from 'dashboard/api/routeSales';

const T = 'ROUTE_SALES.FLEET';

export default {
  name: 'RouteFleet',
  data() {
    return {
      tab: 'trucks',
      trucks: [],
      drivers: [],
      vehicleTypes: [],
      hasInternal: true,
      truck: null,
      driver: null,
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
      const { data } = await RouteSalesAPI.fleet();
      this.trucks = data.trucks;
      this.drivers = data.drivers;
      this.vehicleTypes = data.vehicle_types;
      this.hasInternal = data.has_internal;
    },
    async saveTruck() {
      try {
        await RouteSalesAPI.createTruck(this.truck);
        this.truck = null;
        this.load();
      } catch (e) {
        useAlert(e.response?.data?.error || this.t('ERROR'));
      }
    },
    async saveDriver() {
      try {
        await RouteSalesAPI.createDriver(this.driver);
        this.driver = null;
        this.load();
      } catch (e) {
        useAlert(e.response?.data?.error || this.t('ERROR'));
      }
    },
    copyLink(driver) {
      navigator.clipboard?.writeText(driver.link);
      useAlert(this.t('LINK_COPIED'));
    },
    async resetLink(driver) {
      // eslint-disable-next-line no-alert
      if (!window.confirm(this.t('RESET_CONFIRM', { name: driver.name })))
        return;
      await RouteSalesAPI.resetDriverLink(driver.id);
      useAlert(this.t('LINK_RESET'));
      this.load();
    },
    async setDriver(truck, driverId) {
      await RouteSalesAPI.updateTruck(truck.id, {
        default_driver_id: driverId,
      });
      this.load();
    },
  },
};
</script>

<template>
  <div class="flex flex-col w-full h-full p-6 overflow-y-auto">
    <div class="flex flex-col w-full max-w-5xl gap-4 mx-auto">
      <header>
        <h1 class="m-0 text-xl font-semibold text-slate-900 dark:text-slate-25">
          {{ t('TITLE') }}
        </h1>
        <p class="m-0 mt-1 text-sm text-slate-500">{{ t('SUBTITLE') }}</p>
      </header>
      <p
        v-if="!hasInternal"
        class="p-3 m-0 text-sm rounded-lg bg-amber-50 text-amber-800"
      >
        {{ t('NO_INTERNAL') }}
      </p>
      <nav class="flex gap-1 border-b border-slate-100 dark:border-slate-700">
        <button
          v-for="key in ['trucks', 'drivers']"
          :key="key"
          type="button"
          class="px-3 py-2 -mb-px text-sm bg-transparent rounded-none !border-x-0 !border-t-0 border-b-2"
          :class="
            tab === key
              ? 'border-woot-500 text-woot-600 font-medium'
              : 'border-transparent text-slate-500'
          "
          @click="tab = key"
        >
          {{ t(`TABS.${key}`) }}
        </button>
      </nav>

      <section v-if="tab === 'trucks'" class="flex flex-col gap-2">
        <div>
          <woot-button
            v-if="!truck"
            size="small"
            icon="add"
            :disabled="!vehicleTypes.length"
            @click="
              truck = {
                equipment_type_id: vehicleTypes[0] && vehicleTypes[0].id,
                identifier: '',
                name: '',
                default_driver_id: '',
              }
            "
          >
            {{ t('NEW_TRUCK') }}
          </woot-button>
          <p
            v-if="!vehicleTypes.length"
            class="m-0 mt-1 text-xs text-slate-500"
          >
            {{ t('NO_TYPES') }}
          </p>
        </div>
        <form
          v-if="truck"
          class="grid gap-2 p-3 bg-white border rounded-lg sm:grid-cols-4 dark:bg-slate-800 border-slate-100"
          @submit.prevent="saveTruck"
        >
          <select v-model="truck.equipment_type_id" class="!mb-0">
            <option v-for="vt in vehicleTypes" :key="vt.id" :value="vt.id">
              {{ vt.name }}
            </option>
          </select>
          <input
            v-model="truck.identifier"
            type="text"
            class="!mb-0"
            :placeholder="t('PLATES')"
          />
          <input
            v-model="truck.name"
            type="text"
            class="!mb-0"
            :placeholder="t('NAME')"
          />
          <select v-model="truck.default_driver_id" class="!mb-0">
            <option value="">{{ t('NO_DRIVER') }}</option>
            <option v-for="d in drivers" :key="d.id" :value="d.id">
              {{ d.name }}
            </option>
          </select>
          <div class="flex justify-end gap-2 sm:col-span-4">
            <woot-button
              type="button"
              size="small"
              variant="clear"
              color-scheme="secondary"
              @click="truck = null"
            >
              {{ t('CANCEL') }}
            </woot-button>
            <woot-button type="submit" size="small">
              {{ t('SAVE') }}
            </woot-button>
          </div>
        </form>
        <div
          v-for="tr in trucks"
          :key="tr.id"
          class="flex flex-wrap items-center gap-3 px-3 py-2 text-sm bg-white rounded-lg dark:bg-slate-800"
        >
          <span class="font-mono font-semibold">{{
            tr.identifier || '—'
          }}</span>
          <span class="flex-1">{{ tr.name }}</span>
          <select
            class="!mb-0 !w-48 !h-8 !py-0 text-sm"
            :value="tr.default_driver_id || ''"
            @change="setDriver(tr, $event.target.value)"
          >
            <option value="">{{ t('NO_DRIVER') }}</option>
            <option v-for="d in drivers" :key="d.id" :value="d.id">
              {{ d.name }}
            </option>
          </select>
        </div>
        <p v-if="!trucks.length" class="m-0 text-sm text-slate-500">
          {{ t('EMPTY_TRUCKS') }}
        </p>
      </section>

      <section v-else class="flex flex-col gap-2">
        <div>
          <woot-button
            v-if="!driver"
            size="small"
            icon="add"
            @click="driver = { name: '', phone_number: '' }"
          >
            {{ t('NEW_DRIVER') }}
          </woot-button>
        </div>
        <form
          v-if="driver"
          class="grid gap-2 p-3 bg-white border rounded-lg sm:grid-cols-3 dark:bg-slate-800 border-slate-100"
          @submit.prevent="saveDriver"
        >
          <input
            v-model="driver.name"
            type="text"
            class="!mb-0"
            :placeholder="t('NAME')"
          />
          <input
            v-model="driver.phone_number"
            type="tel"
            class="!mb-0"
            :placeholder="t('PHONE')"
          />
          <div class="flex justify-end gap-2">
            <woot-button
              type="button"
              size="small"
              variant="clear"
              color-scheme="secondary"
              @click="driver = null"
            >
              {{ t('CANCEL') }}
            </woot-button>
            <woot-button type="submit" size="small">
              {{ t('SAVE') }}
            </woot-button>
          </div>
        </form>
        <div
          v-for="d in drivers"
          :key="d.id"
          class="flex items-center gap-3 px-3 py-2 text-sm bg-white rounded-lg dark:bg-slate-800"
        >
          <span class="flex-1">{{ d.name }}</span>
          <span class="text-slate-500">{{ d.phone_number || '—' }}</span>
          <!-- Su liga fija: la guarda una vez en su celular y funciona sin señal -->
          <woot-button
            size="tiny"
            variant="smooth"
            icon="copy"
            @click="copyLink(d)"
          >
            {{ t('COPY_LINK') }}
          </woot-button>
          <woot-button
            size="tiny"
            variant="clear"
            color-scheme="secondary"
            @click="resetLink(d)"
          >
            {{ t('RESET_LINK') }}
          </woot-button>
        </div>
        <p v-if="!drivers.length" class="m-0 text-sm text-slate-500">
          {{ t('EMPTY_DRIVERS') }}
        </p>
      </section>
    </div>
  </div>
</template>
