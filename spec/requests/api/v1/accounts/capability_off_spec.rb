# frozen_string_literal: true

require 'rails_helper'

# Plan-Organizador-Sectores §8 — con la capacidad apagada en Ajustes › Tu empresa, el servidor no la deja usar.
RSpec.describe 'Capacidad apagada' do
  let(:account) { create(:account) }
  let(:admin) { create(:user, account: account, role: :administrator) }
  let(:headers) { admin.create_new_auth_token }
  let(:base) { "/api/v1/accounts/#{account.id}" }

  def turn_off(*keys)
    account.update!(custom_attributes: { 'kontrolya' => { 'capabilities' => keys.index_with(false) } })
  end

  it 'mantenimientos y tipos de equipo: no se crean, pero la lista que comparten otras pantallas sí sale' do
    turn_off('maintenance', 'equipment', 'workshop')
    post "#{base}/maintenance_plans", params: { maintenance_plan: { title: 'x' } }, headers: headers, as: :json
    expect(response).to have_http_status(:forbidden)
    expect(response.parsed_body).to include('capability' => 'maintenance')

    post "#{base}/equipment_types", params: { equipment_type: { name: 'Auto' } }, headers: headers, as: :json
    expect(response).to have_http_status(:forbidden)

    get "#{base}/equipment_types", headers: headers, as: :json
    expect(response).to have_http_status(:ok)
  end

  it 'Agendar visitas (trabajo en campo) se apaga, pero «Mis visitas» sigue con las visitas del vendedor' do
    turn_off('field')
    get "#{base}/field_dispatch", headers: headers, as: :json
    expect(response).to have_http_status(:forbidden)

    contact = create(:contact, account: account)
    work_order = CaseType.create!(account: account, name: 'Servicio', color: '#0d9488', case_class: :work_order)
    order = CaseTicket.create!(account: account, title: 'Servicio', contact: contact, case_type: work_order, assignee: admin)
    at = Time.zone.now.change(hour: 10)
    CaseMeeting.create!(account: account, contact: contact, title: 'Visita a cliente', starts_at: at, ends_at: at + 1.hour,
                        organizer: admin, is_visit: true)
    CaseMeeting.create!(account: account, case_ticket: order, title: 'Visita OT', starts_at: at, ends_at: at + 1.hour, organizer: admin)
    get "#{base}/field_visits", params: { day: Time.zone.today.to_s }, headers: headers, as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body['visits'].pluck('kind')).not_to include('order')
    expect(response.parsed_body['visits'].size).to eq(1)
    expect(response.parsed_body['orders']).to be(false)

    get "#{base}/field_visits/history", headers: headers, as: :json
    expect(response).to have_http_status(:forbidden)
  end

  it 'sin Portal de servicio la liga del cliente es la del reporte (ahí también califica)' do
    ticket = CaseTicket.create!(account: account, title: 'Falla', contact: create(:contact, account: account))
    token = ticket.ensure_report_token!
    expect(Field::Messages.portal_url(ticket)).to end_with("/servicio/#{token}")

    turn_off('portals')
    expect(Field::Messages.portal_url(ticket.reload)).to end_with("/reporte/#{token}")
    get "/servicio/#{token}"
    expect(response).to redirect_to("/reporte/#{token}")
  end
end
