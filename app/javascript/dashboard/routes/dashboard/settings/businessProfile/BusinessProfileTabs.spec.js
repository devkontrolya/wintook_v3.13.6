// 2026-12-01 — «Configuración de cuenta» dentro de Tu empresa: Datos, Marca y Asistente son pestañas que muestran
// su parte de account/Index.vue; abre en «Datos».
import { shallowMount } from '@vue/test-utils';
import BusinessProfile from './BusinessProfile.vue';

const mountProfile = section =>
  shallowMount(BusinessProfile, {
    methods: { load: vi.fn() },
    mocks: {
      $t: key => key,
      $route: { query: section ? { section } : {} },
      $router: { replace: vi.fn(() => Promise.resolve()) },
    },
  });

describe('BusinessProfile — pestañas', () => {
  it('abre en Datos, con todas las pestañas y el Asistente al final', () => {
    const wrapper = mountProfile();
    expect(wrapper.vm.sections.map(s => s.key)).toEqual([
      'datos',
      'marca',
      'modulos',
      'voz',
      'interno',
      'asistente',
    ]);
    expect(wrapper.vm.accountPart).toBe('data');
  });

  it('Marca y Asistente muestran su parte de la configuración de la cuenta', () => {
    expect(mountProfile('marca').vm.accountPart).toBe('brand');
    expect(mountProfile('asistente').vm.accountPart).toBe('assistant');
    expect(mountProfile('modulos').vm.accountPart).toBe('');
    // «Capacidades» ya no existe (2026-12-03): una liga vieja abre en Datos.
    expect(mountProfile('capacidades').vm.section).toBe('datos');
  });
});
