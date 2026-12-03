# frozen_string_literal: true

# 2026-12-03: lo de base viene prendido para TODAS las cuentas (las que ya existen y las nuevas):
# Proyectos y Órdenes de trabajo, los casos (Inicio, Servicio, Cotizaciones, Agenda…), Oportunidades, la Agenda
# (calendario), la base de conocimiento, las plantillas de WhatsApp y su coexistencia, Instagram y Telegram.
# Las cuentas nuevas lo toman de ACCOUNT_LEVEL_FEATURE_DEFAULTS (config/features.yml ya las trae prendidas).
# No incluye erp_connection (integración que se configura con el sistema del cliente).
class BaseFeaturesForEveryone < ActiveRecord::Migration[7.0]
  FLAGS = %w[case_project case_work_order case_management case_commercial google_calendar knowledge_base_config
             whatsapp_templates whatsapp_coexistence channel_instagram channel_telegram].freeze

  def up
    Account.find_each do |account|
      missing = FLAGS.reject { |flag| account.feature_enabled?(flag) }
      account.enable_features!(*missing) if missing.any?
    end
    turn_on_for_new_accounts
  end

  def down; end

  private

  def turn_on_for_new_accounts
    config = InstallationConfig.find_by(name: 'ACCOUNT_LEVEL_FEATURE_DEFAULTS')
    return unless config

    value = config.value.map(&:to_h).map(&:stringify_keys)
    value.each { |feature| feature['enabled'] = true if FLAGS.include?(feature['name']) }
    (FLAGS - value.pluck('name')).each { |flag| value << { 'name' => flag, 'enabled' => true } }
    config.update!(value: value)
  end
end
