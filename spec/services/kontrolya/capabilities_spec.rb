# frozen_string_literal: true

require 'rails_helper'

# Plan-Organizador-Sectores, Fase 0: capacidades por capas (empresa > sector > General), bandera y dependencias.
RSpec.describe Kontrolya::Capabilities do
  let(:account) { create(:account) }

  def profile(data)
    account.update!(custom_attributes: account.custom_attributes.to_h.merge('kontrolya' => data))
    account.reload
  end

  it 'el catálogo es válido: dependencias y sectores con capacidades que existen, sin ciclos' do
    keys = described_class.keys
    described_class::CATALOG.each do |key, cap|
      expect(Array(cap['depends']) - keys).to be_empty, key
      expect(cap['status']).to be_in(%w[ready planned])
    end
    described_class::SECTORS.each do |key, sector|
      expect(sector['capabilities'].to_h.keys - keys).to be_empty, key
      expect(sector['capabilities'].to_h.values - %w[base optional available]).to be_empty, key
    end
    keys.each { |key| expect(described_class.new(account).on?(key)).to be_in([true, false]) }
  end

  it 'una cuenta de antes queda en General con todo prendido (salvo lo que pide bandera)' do
    caps = described_class.new(account)
    expect(caps.sector_key).to eq('general')
    expect(caps.on?(:workshop)).to be(true)
    expect(caps.on?(:projects)).to be(false)
    account.enable_features!('case_project')
    expect(described_class.new(account.reload).on?(:projects)).to be(true)
  end

  it 'las generales van en cualquier sector y no se apagan; los sectores solo listan las suyas' do
    general = described_class.keys.select { |key| described_class.general?(key) }
    expect(general).to include('quotes', 'collections', 'contracts', 'appointments', 'events')
    described_class::SECTORS.each_value { |s| expect(s['capabilities'].to_h.keys & general).to be_empty }
    profile('sector' => 'trading', 'capabilities' => { 'quotes' => false, 'collections' => false })
    caps = account.capabilities
    general.each { |key| expect(caps.on?(key)).to be(true), key }
    expect(caps.source(:collections)).to eq('general')
  end

  it 'el sector recomienda: base siempre, optional prendida, available y lo que no trae apagado' do
    profile('sector' => 'technical_service')
    caps = account.capabilities
    expect(caps.on?(:equipment)).to be(true)
    expect(caps.on?(:field)).to be(true)
    expect(caps.on?(:projects)).to be(false)
    expect(caps.on?(:obligations)).to be(false)
    profile('sector' => 'trading')
    expect(account.capability?(:workshop)).to be(false)
  end

  it 'lo que decide la empresa manda, salvo las base; las dependencias apagadas apagan' do
    profile('sector' => 'technical_service',
            'capabilities' => { 'obligations' => true, 'equipment' => false, 'field' => false })
    caps = account.capabilities
    expect(caps.on?(:obligations)).to be(true)
    expect(caps.on?(:equipment)).to be(true)
    expect(caps.on?(:field)).to be(false)
    expect(caps.source(:obligations)).to eq('company')

    profile('sector' => 'general', 'capabilities' => { 'client_documents' => true, 'equipment' => false })
    expect(account.capability?(:workshop)).to be(false)
  end

  it 'el taller solo está activo con la capacidad prendida y su tipo de caso' do
    account.enable_features!('case_work_order')
    Workshop::Setup.new(account, presets: %w[vehicle]).call
    expect(Workshop::Setup.active?(account.reload)).to be(true)
    profile('capabilities' => { 'workshop' => false })
    expect(Workshop::Setup.active?(account)).to be(false)
  end

  it 'Pagos del cliente va siempre con Obligaciones: no sale en la lista ni se prende sola' do
    profile('sector' => 'trading')
    expect(account.capabilities.on?(:client_payments)).to be(false)
    expect(account.capabilities.as_json[:capabilities].pluck(:key)).not_to include('client_payments')
    profile('sector' => 'trading', 'capabilities' => { 'obligations' => true, 'client_tasks' => true })
    caps = described_class.new(account)
    expect([caps.on?(:obligations), caps.on?(:client_payments)]).to eq([true, true])
  end

  it 'las nuevas salen con la etiqueta Beta' do
    rows = described_class.new(account).as_json[:capabilities].index_by { |row| row[:key] }
    expect(%w[workshop workshop_internal route_sales travel_expenses obligations].map { |key| rows[key][:beta] }).to all(be(true))
    expect(rows['quotes'][:beta]).to be(false)
  end

  it 'una cuenta nueva arranca solo con lo incluido para todos, hasta que elige su sector' do
    fresh = Account.create!(name: 'Recién creada')
    caps = described_class.new(fresh)
    expect(caps.sector_pending?).to be(true)
    expect(caps.enabled).to match_array(described_class.keys.select { |key| described_class.general?(key) && caps.on?(key) })
    expect(caps.on?(:workshop)).to be(false)
    expect(caps.as_json[:sectors].pluck(:key)).not_to include('starter')

    fresh.update!(custom_attributes: fresh.custom_attributes.merge('kontrolya' => { 'sector' => 'professional_services' }))
    expect(described_class.new(fresh.reload).on?(:obligations)).to be(true)
  end

  it 'las cuentas de antes (sin nada guardado) siguen en General, con todo' do
    account.update_columns(custom_attributes: {}) # rubocop:disable Rails/SkipsModelValidations
    expect(described_class.new(account.reload).sector_key).to eq('general')
  end
end
