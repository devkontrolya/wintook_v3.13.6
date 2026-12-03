# frozen_string_literal: true

# 2026-12-03: Proyectos es de base. Prende la bandera case_project en todas las cuentas y en las que se creen
# (ACCOUNT_LEVEL_FEATURE_DEFAULTS; config/features.yml ya la trae prendida).
class ProjectsForEveryone < ActiveRecord::Migration[7.0]
  def up
    Account.find_each { |account| account.enable_features!('case_project') unless account.feature_enabled?('case_project') }

    config = InstallationConfig.find_by(name: 'ACCOUNT_LEVEL_FEATURE_DEFAULTS')
    return unless config

    value = config.value.map do |feature|
      feature = feature.to_h.stringify_keys
      feature['name'] == 'case_project' ? feature.merge('enabled' => true) : feature
    end
    value << { 'name' => 'case_project', 'enabled' => true } if value.none? { |f| f['name'] == 'case_project' }
    config.update!(value: value)
  end

  def down; end
end
