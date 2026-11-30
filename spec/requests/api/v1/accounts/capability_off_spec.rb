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

  it 'Agendar rutas (trabajo en campo) se apaga' do
    turn_off('field')
    get "#{base}/field_dispatch", headers: headers, as: :json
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
