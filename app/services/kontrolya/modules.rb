# frozen_string_literal: true

# Módulos de Kontrolya (2026-12-03): paquetes comerciales de capacidades (config/kontrolya/modules.yml). Cada cuenta
# guarda su estado en accounts.custom_attributes['kontrolya']['modules']:
#   { 'workshop' => { 'status' => 'active' | 'trial', 'until' => '2027-01-02', 'by' => user_id, 'at' => iso8601 } }
# Activo: lo activó Kontrolya (súper administrador). Prueba: la activa el cliente una vez (trial_days) y se apaga sola al
# vencer. Apagar un módulo solo oculta: los datos se quedan. Las cuentas de antes quedaron con lo que ya usaban
# (migración 20261208140000).
#
#   Kontrolya::Modules.new(account).open?(:workshop)        activo o en prueba vigente
#   Kontrolya::Modules.module_of(:route_sales)               'route_sales' (el módulo de esa capacidad)
class Kontrolya::Modules
  CATALOG = YAML.safe_load(Rails.root.join('config/kontrolya/modules.yml').read).freeze
  BY_CAPABILITY = CATALOG.flat_map { |key, mod| Array(mod['capabilities']).map { |cap| [cap, key] } }.to_h.freeze

  def self.keys = CATALOG.keys
  def self.module_of(capability) = BY_CAPABILITY[capability.to_s]

  def initialize(account)
    @account = account
  end

  def kontrolya = @account.custom_attributes.to_h[Kontrolya::Capabilities::KEY].to_h
  def saved = kontrolya['modules'].to_h

  # Las cuentas de antes (sin 'modules' guardado) tienen todos los módulos, como siempre.
  def legacy? = !kontrolya.key?('modules')

  def state(key)
    return 'active' if legacy?

    entry = saved[key.to_s].to_h
    return 'off' if entry.blank?
    return 'active' if entry['status'] == 'active'

    trial_until(key) && Date.current <= trial_until(key) ? 'trial' : 'expired'
  end

  def open?(key) = %w[active trial].include?(state(key))

  def trial_until(key)
    value = saved.dig(key.to_s, 'until')
    value.present? ? Date.parse(value) : nil
  end

  # El cliente la activa una vez; si ya la probó o ya lo tiene, no.
  def start_trial!(key, user)
    key = key.to_s
    raise ArgumentError, I18n.t('kontrolya.modules.unknown') unless CATALOG.key?(key)
    raise ArgumentError, I18n.t('kontrolya.modules.trial_used') if saved.key?(key)

    days = CATALOG.dig(key, 'trial_days').to_i
    write(key, 'status' => 'trial', 'until' => (Date.current + days).iso8601, 'by' => user&.id)
  end

  # Kontrolya (súper administrador): activo, prueba (con días) o apagado.
  def set!(key, status, days: nil)
    key = key.to_s
    raise ArgumentError, I18n.t('kontrolya.modules.unknown') unless CATALOG.key?(key)

    case status.to_s
    when 'active' then write(key, 'status' => 'active')
    when 'trial' then write(key, 'status' => 'trial', 'until' => (Date.current + (days || CATALOG.dig(key, 'trial_days')).to_i).iso8601)
    else write(key, nil)
    end
  end

  # Las cuentas de antes: activo todo módulo del que ya tenían alguna capacidad prendida.
  def grandfather!
    return unless legacy?

    capabilities = Kontrolya::Capabilities.new(@account, ignore_modules: true)
    used = CATALOG.select { |_key, mod| Array(mod['capabilities']).any? { |cap| capabilities.on?(cap) } }.keys
    store(used.index_with { { 'status' => 'active', 'at' => Time.current.iso8601, 'grandfathered' => true } })
  end

  def as_json(*)
    CATALOG.map do |key, mod|
      { key: key, name: mod['name'], about: mod['about'], for: mod['for'], capabilities: Array(mod['capabilities']),
        trial_days: mod['trial_days'], state: state(key), until: trial_until(key)&.iso8601,
        can_trial: !legacy? && !saved.key?(key) }
    end
  end

  private

  def write(key, entry)
    modules = saved.dup
    entry ? modules[key] = entry.merge('at' => Time.current.iso8601) : modules.delete(key)
    store(modules)
  end

  def store(modules)
    attrs = @account.custom_attributes.to_h
    kontrolya = attrs[Kontrolya::Capabilities::KEY].to_h.merge('modules' => modules)
    @account.update!(custom_attributes: attrs.merge(Kontrolya::Capabilities::KEY => kontrolya))
  end
end
