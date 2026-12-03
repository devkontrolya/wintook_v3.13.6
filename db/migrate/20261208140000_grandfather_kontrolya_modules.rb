# Módulos de Kontrolya (2026-12-03): las cuentas de antes quedan con activo cada módulo del que ya usaban alguna
# capacidad (nada se les apaga); los demás quedan disponibles para probar. Las cuentas nuevas nacen sin módulos.
class GrandfatherKontrolyaModules < ActiveRecord::Migration[7.0]
  def up
    Account.find_each { |account| Kontrolya::Modules.new(account).grandfather! }
  end

  def down; end
end
