# 2026-12-03: el sector deja de decidir qué está prendido. Lo que a cada cuenta le prendía o apagaba su sector se
# guarda como elección de la empresa, para que nada le cambie. El sector queda guardado (recetas por giro de después).
class FreezeSectorCapabilities < ActiveRecord::Migration[7.0]
  def up
    Account.find_each do |account|
      before = Kontrolya::Capabilities.new(account, ignore_modules: true, by_sector: true)
      # Lo que elegía (empresa o sector), sin bandera ni dependencias: esas siguen decidiendo solas.
      chosen = Kontrolya::Capabilities.switchable_keys.index_with { |key| before.send(:chosen?, key) }
      attrs = account.custom_attributes.to_h
      kontrolya = attrs[Kontrolya::Capabilities::KEY].to_h
      account.update_columns(custom_attributes: attrs.merge(Kontrolya::Capabilities::KEY => kontrolya.merge('capabilities' => chosen))) # rubocop:disable Rails/SkipsModelValidations
    end
  end

  def down; end
end
