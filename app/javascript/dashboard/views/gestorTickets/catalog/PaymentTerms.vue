<!--
  Catálogos › Condiciones de pago: «Contado», «Crédito 30 días»… Se eligen en la cotización y en el cliente (sus
  cotizaciones nuevas la toman); una puede ser la predeterminada de la cuenta. Las comunes se agregan con un clic.
  Una que ya se usa no se borra: se desactiva. La cambia quien edita el catálogo (Ventas en «Todo»).
-->
<script>
import { useAlert } from 'dashboard/composables';
import PaymentTermsAPI from 'dashboard/api/paymentTerms';

const T = 'PAYMENT_TERMS';
const blank = () => ({ id: null, name: '', active: true, is_default: false });

export default {
  name: 'PaymentTerms',
  props: {
    // Dentro de Catálogos › Condiciones de venta (SalesConditions): sin su título ni el botón del menú.
    embedded: { type: Boolean, default: false },
  },
  data() {
    return {
      terms: [],
      presets: [],
      canEdit: false,
      loading: true,
      saving: false,
      form: null,
      picked: [],
    };
  },
  mounted() {
    this.load();
  },
  methods: {
    t(key, params) {
      return this.$t(`${T}.${key}`, params);
    },
    apply(data) {
      this.terms = data.payment_terms || [];
      this.presets = data.presets || [];
      this.canEdit = !!data.can_edit;
      this.picked = [];
    },
    errorOf(e) {
      const error = e && e.response && e.response.data && e.response.data.error;
      return error || this.t('SAVE_ERROR');
    },
    async load() {
      try {
        const { data } = await PaymentTermsAPI.list();
        this.apply(data);
      } catch {
        useAlert(this.t('LOAD_ERROR'));
      } finally {
        this.loading = false;
      }
    },
    async run(request) {
      this.saving = true;
      try {
        const { data } = await request();
        this.apply(data);
        useAlert(this.t('SAVED'));
        return true;
      } catch (e) {
        useAlert(this.errorOf(e));
        return false;
      } finally {
        this.saving = false;
      }
    },
    addPresets(names) {
      return this.run(() => PaymentTermsAPI.addPresets(names));
    },
    edit(term) {
      this.form = term ? { ...term } : blank();
    },
    async save() {
      const { id, name, active, is_default: isDefault } = this.form;
      const payload = {
        name,
        active: active || isDefault,
        is_default: isDefault,
      };
      const ok = await this.run(() =>
        id ? PaymentTermsAPI.change(id, payload) : PaymentTermsAPI.add(payload)
      );
      if (ok) this.form = null;
    },
    makeDefault(term) {
      return this.run(() =>
        PaymentTermsAPI.change(term.id, { is_default: true, active: true })
      );
    },
    toggleActive(term) {
      return this.run(() =>
        PaymentTermsAPI.change(term.id, { active: !term.active })
      );
    },
    remove(term) {
      // eslint-disable-next-line no-alert
      if (!window.confirm(this.t('REMOVE_CONFIRM', { name: term.name })))
        return;
      this.run(() => PaymentTermsAPI.remove(term.id));
    },
    used(term) {
      return term.quotes + term.clients > 0;
    },
  },
};
</script>

<template>
  <div
    class="flex flex-col w-full h-full min-h-0 overflow-y-auto"
    :class="embedded ? 'px-6 pb-6' : 'p-4'"
  >
    <div class="flex items-start gap-2 mb-4">
      <woot-sidemenu-icon v-if="!embedded" />
      <div class="flex-1">
        <h1
          v-if="!embedded"
          class="m-0 text-xl font-bold text-slate-800 dark:text-slate-100"
        >
          {{ t('TITLE') }}
        </h1>
        <p
          class="m-0 text-sm text-slate-600 dark:text-slate-400"
          :class="{ 'mt-1': !embedded }"
        >
          {{ t('SUBTITLE') }}
        </p>
      </div>
      <woot-button v-if="canEdit" size="small" icon="add" @click="edit(null)">
        {{ t('NEW') }}
      </woot-button>
    </div>

    <p v-if="loading" class="text-sm text-slate-500">{{ t('LOADING') }}</p>
    <template v-else>
      <section
        v-if="canEdit && presets.length"
        class="p-3 mb-4 border rounded-lg border-slate-200 dark:border-slate-700"
      >
        <h3 class="m-0 mb-1 text-sm font-semibold">{{ t('PRESETS') }}</h3>
        <p class="m-0 mb-2 text-xs text-slate-500">{{ t('PRESETS_HINT') }}</p>
        <label
          v-for="preset in presets"
          :key="preset"
          class="flex items-center gap-2 py-0.5 text-sm"
        >
          <input v-model="picked" type="checkbox" :value="preset" />
          {{ preset }}
        </label>
        <div class="flex gap-2 mt-2">
          <woot-button
            size="small"
            :disabled="!picked.length || saving"
            @click="addPresets(picked)"
          >
            {{ t('ADD_PICKED') }}
          </woot-button>
          <woot-button
            size="small"
            variant="smooth"
            :disabled="saving"
            @click="addPresets(presets)"
          >
            {{ t('ADD_ALL') }}
          </woot-button>
        </div>
      </section>

      <p v-if="!terms.length" class="text-sm text-slate-500">
        {{ t('EMPTY') }}
      </p>
      <table v-else class="w-full text-sm">
        <thead>
          <tr class="text-xs text-left uppercase text-slate-500">
            <th class="py-2">{{ t('NAME') }}</th>
            <th>{{ t('QUOTES') }}</th>
            <th>{{ t('CLIENTS') }}</th>
            <th />
          </tr>
        </thead>
        <tbody>
          <tr
            v-for="term in terms"
            :key="term.id"
            class="border-t border-slate-100 dark:border-slate-800"
            :class="term.active ? '' : 'opacity-50'"
          >
            <td class="py-2 font-medium">
              {{ term.name }}
              <span
                v-if="term.is_default"
                class="px-1.5 py-0.5 ml-1 text-xs rounded bg-woot-50 text-woot-700 dark:bg-woot-800 dark:text-woot-100"
              >
                {{ t('DEFAULT') }}
              </span>
              <span v-if="!term.active" class="ml-1 text-xs text-slate-500">
                · {{ t('INACTIVE') }}
              </span>
            </td>
            <td class="tabular-nums">{{ term.quotes }}</td>
            <td class="tabular-nums">{{ term.clients }}</td>
            <td class="text-right whitespace-nowrap">
              <template v-if="canEdit">
                <woot-button
                  v-if="!term.is_default"
                  size="tiny"
                  variant="clear"
                  :disabled="saving"
                  @click="makeDefault(term)"
                >
                  {{ t('MAKE_DEFAULT') }}
                </woot-button>
                <woot-button
                  size="tiny"
                  variant="clear"
                  icon="edit"
                  :title="t('EDIT')"
                  @click="edit(term)"
                />
                <woot-button
                  v-if="used(term) && !term.is_default"
                  size="tiny"
                  variant="clear"
                  :disabled="saving"
                  @click="toggleActive(term)"
                >
                  {{ term.active ? t('DEACTIVATE') : t('ACTIVATE') }}
                </woot-button>
                <woot-button
                  v-else-if="!used(term)"
                  size="tiny"
                  variant="clear"
                  color-scheme="alert"
                  icon="delete"
                  :title="t('REMOVE')"
                  :disabled="saving"
                  @click="remove(term)"
                />
              </template>
            </td>
          </tr>
        </tbody>
      </table>
      <p class="mt-3 text-xs text-slate-500">{{ t('HINT') }}</p>
    </template>

    <woot-modal v-if="form" show :on-close="() => (form = null)">
      <div class="flex flex-col gap-3 p-6">
        <h3 class="m-0 text-lg font-semibold">
          {{ form.id ? t('EDIT') : t('NEW') }}
        </h3>
        <label class="text-sm">
          {{ t('NAME') }}
          <input
            v-model="form.name"
            type="text"
            maxlength="60"
            :placeholder="t('NAME_PLACEHOLDER')"
          />
        </label>
        <p v-if="form.id" class="m-0 text-xs text-slate-500">
          {{ t('RENAME_HINT') }}
        </p>
        <label class="flex items-center gap-2 text-sm">
          <input v-model="form.is_default" type="checkbox" />
          {{ t('IS_DEFAULT') }}
        </label>
        <label class="flex items-center gap-2 text-sm">
          <input
            v-model="form.active"
            type="checkbox"
            :disabled="form.is_default"
          />
          {{ t('ACTIVE') }}
        </label>
        <div class="flex justify-end gap-2">
          <woot-button variant="clear" @click="form = null">
            {{ t('CANCEL') }}
          </woot-button>
          <woot-button
            :disabled="!form.name.trim() || saving"
            :is-loading="saving"
            @click="save"
          >
            {{ t('SAVE') }}
          </woot-button>
        </div>
      </div>
    </woot-modal>
  </div>
</template>
