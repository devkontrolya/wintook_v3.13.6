# frozen_string_literal: true

# Plan-Organizador-Sectores F1.3 «Horas cobrables» (C-HORAS-COBR, capacidad :billable_hours). Cada tiempo dedicado
# dice cómo se cobra (case_time_entries.billing y task_reports.billing):
#   included   entra en la póliza (lo descuenta Contracts::Included; nulo cuenta igual)
#   billable   se le cobra aparte, con su tarifa
#   internal   no se cobra ni descuenta (trabajo interno)
# Por omisión (al registrarlo, con la capacidad prendida): «póliza» si el cliente tiene un contrato activo con horas
# incluidas (y la capacidad :included); si no, «cobrable». Sin cliente: «interno».
# Tarifa: la de la organización (organizations.hourly_rate) o, si no, el precio del producto del catálogo que eligió
# la cuenta (accounts.custom_attributes['kontrolya']['billable_item_id']).
module BillableHours
  KINDS = %w[included billable internal].freeze

  module_function

  def on?(account) = account.capability?(:billable_hours)

  def normalize(value) = KINDS.include?(value.to_s) ? value.to_s : nil

  # Cómo se cobra por omisión lo que se le trabaja a este cliente.
  def default_for(account, contact_id, organization_id)
    return unless on?(account)
    return 'internal' if contact_id.blank? && organization_id.blank?

    hours_policy?(account, contact_id, organization_id) ? 'included' : 'billable'
  end

  def hours_policy?(account, contact_id, organization_id)
    return false unless account.capability?(:included)

    Contracts::Included.of_customer(account.contracts.active.includes(:contract_type), contact_id, organization_id)
                       .any? { |contract| contract.included_plan&.dig('kind') == 'hours' }
  end

  def item_id(account) = account.custom_attributes.to_h.dig(Kontrolya::Capabilities::KEY, 'billable_item_id')

  def item(account)
    id = item_id(account)
    id.present? ? account.catalog_items.find_by(id: id) : nil
  end

  # Tarifa por hora del cliente (sin impuestos, como el precio del catálogo).
  def rate(account, organization)
    organization&.hourly_rate.presence&.to_d || item(account)&.price&.to_d || BigDecimal('0')
  end

  def save_item!(account, item_id)
    item = item_id.present? ? account.catalog_items.find(item_id) : nil
    data = account.custom_attributes.to_h[Kontrolya::Capabilities::KEY].to_h.merge('billable_item_id' => item&.id)
    account.update!(custom_attributes: account.custom_attributes.to_h.merge(Kontrolya::Capabilities::KEY => data))
    item
  end
end
