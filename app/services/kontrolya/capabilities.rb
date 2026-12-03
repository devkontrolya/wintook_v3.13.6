# frozen_string_literal: true

# Plan-Organizador-Sectores, Fase 0 — qué capacidades tiene prendidas una cuenta. Junta las capas:
#   0. las generales (general: true en capabilities.yml): para todos, en cualquier sector, no se apagan
#   1. lo que decidió la empresa (Ajustes › Tu empresa › Capacidades)
#   2. lo que recomienda su sector (config/kontrolya/sectors.yml: base, optional, available)
#   3. General (las cuentas de antes): todo lo que existe va prendido
# y respeta la bandera de Kontrolya (flag) y las dependencias. Se guarda en
# accounts.custom_attributes['kontrolya'] = { 'sector' => 'technical_service', 'capabilities' => { 'renewals' => false } }.
#
#   Kontrolya::Capabilities.new(account).on?(:renewals)   (o account.capability?(:renewals))
class Kontrolya::Capabilities
  CATALOG = YAML.safe_load(Rails.root.join('config/kontrolya/capabilities.yml').read).freeze
  SECTORS = YAML.safe_load(Rails.root.join('config/kontrolya/sectors.yml').read).freeze
  DEFAULT_SECTOR = 'general'
  # Una cuenta nueva arranca aquí: solo lo incluido para todos, hasta que elija su sector (las de antes: General).
  STARTER_SECTOR = 'starter'
  TURNED_ON = %w[base optional].freeze
  KEY = 'kontrolya'

  def self.keys = CATALOG.keys

  def self.general?(key) = CATALOG.dig(key.to_s, 'general') == true

  # Las que se prenden y apagan (las del sector). Las que son parte de otra van con ella.
  def self.switchable_keys = keys.reject { |key| general?(key) || part_of(key) }

  def self.part_of(key) = CATALOG.dig(key.to_s, 'part_of')

  # ignore_modules: lo que tendría prendido sin mirar los módulos (para la migración de las cuentas de antes).
  def initialize(account, ignore_modules: false)
    @account = account
    @memo = {}
    @modules = ignore_modules ? nil : Kontrolya::Modules.new(account)
  end

  attr_reader :account

  def saved = account.custom_attributes.to_h[KEY].to_h

  def sector_key = SECTORS.key?(saved['sector']) ? saved['sector'] : DEFAULT_SECTOR

  def sector = SECTORS[sector_key]

  # Todavía no elige a qué se dedica (cuenta nueva).
  def sector_pending? = sector_key == STARTER_SECTOR

  def overrides = saved['capabilities'].to_h

  # Prendida: existe, su bandera está activa, sus dependencias están prendidas y la empresa o el sector la prenden.
  def on?(key, seen = [])
    key = key.to_s
    return @memo[key] if @memo.key?(key)

    parent = self.class.part_of(key)
    @memo[key] = available?(key, seen) && (parent ? on?(parent, seen + [key]) : chosen?(key))
  end

  def enabled = self.class.keys.select { |key| on?(key) }

  # Al pasar a otro sector no se apaga nada de lo que el sector de antes prendía: queda como decisión de la
  # empresa. Desde General (todo prendido) sí se acomoda a lo del sector nuevo.
  def carried_over(new_sector_key)
    return [] if sector['all']

    new_sector = SECTORS[new_sector_key.to_s].to_h
    return [] if new_sector['all']

    self.class.switchable_keys.select do |key|
      on?(key) && source(key).in?(%w[sector base]) && TURNED_ON.exclude?(new_sector.dig('capabilities', key))
    end
  end

  # Cómo la recomienda su sector: general (para todos), base, optional, available o nil (no viene en su sector).
  def role(key)
    return 'general' if self.class.general?(key)

    sector['all'] ? 'optional' : sector.dig('capabilities', key.to_s)
  end

  # De dónde sale su estado (para la pantalla): flag, general, base, company, sector.
  def source(key)
    key = key.to_s
    return 'flag' unless flag_on?(CATALOG[key])
    return role(key) if %w[general base].include?(role(key))

    overrides.key?(key) ? 'company' : 'sector'
  end

  # Para Ajustes › Tu empresa y el súper administrador.
  def as_json(*)
    { sector: sector_key, sector_pending: sector_pending?, sectors: visible_sectors, sector_request: saved['sector_request'],
      capabilities: CATALOG.reject { |_key, cap| cap['part_of'] }.map { |key, cap| capability_row(key, cap) },
      modules: Kontrolya::Modules.new(account).as_json }
  end

  def summary
    text = "#{sector['code']} #{sector['name']} · prendidas: #{enabled.map { |k| CATALOG.dig(k, 'name') }.join(', ')}"
    saved['sector_request'].present? ? "#{text} · Pidió: «#{saved['sector_request']}»" : text
  end

  private

  # Existe, ya está hecha, su bandera está activa y lo que necesita está prendido.
  def available?(key, seen)
    cap = CATALOG[key]
    return false unless cap && cap['status'] == 'ready' && seen.exclude?(key) && flag_on?(cap) && module_open?(key)

    Array(cap['depends']).all? { |dep| on?(dep, seen + [key]) }
  end

  def flag_on?(cap) = cap['flag'].blank? || account.feature_enabled?(cap['flag'])

  # La capacidad de un módulo (Kontrolya::Modules) solo con el módulo activo o en prueba.
  def module_open?(key)
    mod = Kontrolya::Modules.module_of(key)
    mod.nil? || @modules.nil? || @modules.open?(mod)
  end

  def chosen?(key)
    return true if %w[general base].include?(role(key))
    return overrides[key] == true if overrides.key?(key)

    sector['all'] || %w[optional].include?(role(key))
  end

  def capability_row(key, cap)
    mod = Kontrolya::Modules.module_of(key)
    { key: key, code: Array(cap['code']).join(', '), name: cap['name'], about: cap['about'], depends: Array(cap['depends']),
      role: role(key), on: on?(key), source: source(key), locked: !flag_on?(cap), beta: cap['beta'] == true,
      module: mod, module_open: module_open?(key) }
  end

  def visible_sectors
    SECTORS.select { |_k, s| s['visible'] }.map do |key, s|
      { key: key, code: s['code'], name: s['name'], about: s['about'], giros: Array(s['giros']), status: s['status'],
        selectable: s['selectable'] == true, all: s['all'] == true, capabilities: s['capabilities'].to_h }
    end
  end
end
