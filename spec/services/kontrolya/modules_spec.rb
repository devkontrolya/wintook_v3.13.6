# frozen_string_literal: true

require 'rails_helper'

# Módulos de Kontrolya: paquetes comerciales de capacidades (config/kontrolya/modules.yml).
RSpec.describe Kontrolya::Modules do
  let(:account) { create(:account) }

  def profile(data)
    account.update!(custom_attributes: account.custom_attributes.to_h.merge('kontrolya' => data))
    account.reload
  end

  def on?(key) = Kontrolya::Capabilities.new(account.reload).on?(key)

  it 'el catálogo es válido: cada capacidad existe, no es general y está en un solo módulo' do
    caps = Kontrolya::Capabilities::CATALOG
    all = described_class::CATALOG.values.flat_map { |mod| mod['capabilities'] }
    expect(all - caps.keys).to be_empty
    expect(all.select { |key| Kontrolya::Capabilities.general?(key) }).to be_empty
    expect(all.uniq.size).to eq(all.size)
  end

  it 'una cuenta de antes (sin módulos guardados) los tiene todos; la migración deja solo los que usaba' do
    profile('sector' => 'trading', 'capabilities' => { 'route_sales' => true })
    expect(described_class.new(account).state(:workshop)).to eq('active')
    described_class.new(account).grandfather!
    modules = described_class.new(account.reload)
    expect(modules.state(:route_sales)).to eq('active')
    expect(modules.state(:workshop)).to eq('off')
    expect(on?(:route_sales)).to be(true)
  end

  it 'sin el módulo la capacidad no prende aunque se pida; la prueba la prende, se usa una vez y vence sola' do
    profile('sector' => 'general', 'modules' => {})
    expect(on?(:workshop)).to be(false)
    modules = described_class.new(account)
    modules.start_trial!(:workshop, nil)
    expect(on?(:workshop)).to be(true)
    expect(described_class.new(account.reload).state(:workshop)).to eq('trial')
    expect { described_class.new(account).start_trial!(:workshop, nil) }.to raise_error(ArgumentError)

    travel_to 31.days.from_now do
      expect(described_class.new(account.reload).state(:workshop)).to eq('expired')
      expect(on?(:workshop)).to be(false)
    end
  end

  it 'Kontrolya lo activa (sin vencimiento) o lo apaga sin borrar nada' do
    profile('sector' => 'general', 'modules' => {})
    described_class.new(account).set!(:accounting_office, 'active')
    expect(on?(:obligations)).to be(true)
    described_class.new(account.reload).set!(:accounting_office, 'off')
    expect(on?(:obligations)).to be(false)
  end
end
