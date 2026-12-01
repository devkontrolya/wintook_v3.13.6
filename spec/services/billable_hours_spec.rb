# frozen_string_literal: true

require 'rails_helper'

# Plan-Organizador-Sectores F1.3 Horas cobrables: cómo se cobra cada tiempo, la tarifa, el reporte del mes, la
# cotización y las horas de los proyectos contra su presupuesto.
RSpec.describe BillableHours do
  let(:account) { create(:account) }
  let(:owner) { create(:user, account: account, role: :administrator) }
  let(:organization) { account.organizations.create!(name: 'Grupo Norte', kind: 'company') }
  let(:contact) { create(:contact, account: account, name: 'Lucía Pérez', organization_id: organization.id) }
  let(:support) { CaseType.create!(account: account, name: 'Soporte', color: '#3b82f6', case_class: :support) }
  let(:ticket) { CaseTicket.create!(account: account, contact: contact, case_type: support, title: 'Red caída', origin: :manual) }
  let(:hour_item) { account.catalog_items.create!(name: 'Hora de soporte', price: 500, kind: :service) }
  let(:month) { Time.zone.today.strftime('%Y-%m') }

  def log(minutes, billing: nil, on: ticket)
    at = Time.zone.today.beginning_of_month.in_time_zone.change(hour: 10)
    CaseTimeEntry.create!(account: account, case_ticket: on, user: owner, started_at: at, ended_at: at + minutes.minutes,
                          minutes: minutes, billing: billing)
  end

  def hours_policy!
    type = account.contract_types.create!(name: 'Póliza', automation: { included: { kind: 'hours', amount: 10, period: 'month' } })
    account.contracts.create!(contact: contact, contract_type: type, title: 'Soporte', price: 3000, starts_on: Date.new(2026, 1, 1))
  end

  it 'por omisión: póliza si tiene horas incluidas, si no cobrable; sin la capacidad no se toca' do
    expect(log(30).billing).to eq('billable')
    hours_policy!
    expect(log(30).billing).to eq('included')
    expect(described_class.default_for(account, nil, nil)).to eq('internal')
    expect(log(30, billing: 'internal').billing).to eq('internal')

    account.update!(custom_attributes: { 'kontrolya' => { 'capabilities' => { 'billable_hours' => false } } })
    expect(described_class.default_for(account.reload, contact.id, nil)).to be_nil
  end

  it 'el reporte con caso pasa su forma de cobro a la entrada de tiempo' do
    report = TaskReport.create!(account: account, case_ticket: ticket, contact: contact, user: owner, title: 'Revisión',
                                content: 'Listo', minutes: 45, billing: 'internal')
    report.close!
    expect(ticket.time_entries.last).to have_attributes(minutes: 45, billing: 'internal', source: 'report')
  end

  it 'suma lo cobrable del mes por cliente con su tarifa y arma la cotización' do
    described_class.save_item!(account, hour_item.id)
    log(90, billing: 'billable')
    log(60, billing: 'included')
    TaskReport.create!(account: account, organization: organization, contact: contact, user: owner, title: 'Llamada',
                       content: 'Asesoría', minutes: 30, billing: 'billable').close!

    row = BillableHours::Report.new(account, month: month).rows.sole
    expect(row).to include(key: "org-#{organization.id}", hours: 2.0, rate: 500.0, amount: 1000.0, activity_minutes: 30)
    expect(row[:cases].sole).to include(id: ticket.id, minutes: 90)

    organization.update!(hourly_rate: 800)
    row = BillableHours::Report.new(account, month: month).row_for(organization_id: organization.id)
    expect(row).to include(amount: 1600.0, rate_source: 'client')

    quote = BillableHours::QuoteMaker.new(account, owner, row, month).call
    expect(quote.items.sole).to have_attributes(catalog_item_id: hour_item.id, quantity: 2.0, unit_price: 800)
    expect(quote.notes).to include(ticket.folio.to_s)
  end

  it 'proyecto: reales contra presupuesto y aviso al 80 % y al 100 % una sola vez' do
    project_type = CaseType.create!(account: account, name: 'Implementación', color: '#0d9488', case_class: :project)
    project = CaseTicket.create!(account: account, contact: contact, case_type: project_type, title: 'ERP', origin: :manual,
                                 budget_hours: 10, assignee: owner)
    CaseTicketRelation.create!(account: account, ticket: ticket, related_ticket: project, relation_type: :project_member)
    ticket.update!(estimated_hours: 6)
    log(480)

    budget = BillableHours::ProjectBudget.new(project)
    expect(budget.summary).to include(actual_hours: 8.0, estimated_hours: 6.0, percent: 80)
    expect(budget.alert!).to be(true)
    expect(BillableHours::ProjectBudget.new(project.reload).alert!).to be(false)
    log(150, on: project)
    expect(BillableHours::ProjectBudget.alert_all!(account)).to eq(1)
    expect(project.case_tasks.pluck(:title)).to include(a_string_including('va en el 80 %'), a_string_including('todas sus horas'))
  end
end
