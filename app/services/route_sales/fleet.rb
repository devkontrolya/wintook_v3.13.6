# frozen_string_literal: true

# Venta en ruta › Flotilla (Catálogos › Flotilla). Sin catálogo aparte: un camión es un equipo de tu empresa (de una
# organización de uso interno) cuyo tipo es «Vehículo de reparto»; un chofer es un contacto de tu empresa con
# custom_attributes['puesto'] = 'chofer'. Así el taller interno, los viáticos y el reparto usan el mismo camión.
module RouteSales::Fleet
  DRIVER = 'chofer'

  module_function

  def internal_ids(account) = account.internal_org_ids.presence || [0]

  def trucks(account)
    account.customer_assets.active.joins(:equipment_type).where(equipment_types: { delivery_vehicle: true })
           .where(organization_id: internal_ids(account)).includes(:equipment_type, :default_driver).order(:name)
  end

  def drivers(account)
    account.contacts.where(organization_id: internal_ids(account))
           .where("contacts.custom_attributes ->> 'puesto' = ?", DRIVER).order(:name)
  end

  # El primer contacto de tu empresa es el dueño de los camiones (un equipo siempre tiene contacto).
  def owner_contact(account)
    org = account.organizations.internal_use.ordered.first
    raise ArgumentError, I18n.t('route_sales.errors.no_internal_org') unless org

    account.contacts.where(organization_id: org.id).order(:id).first ||
      account.contacts.create!(name: org.name, organization_id: org.id)
  end

  def create_truck!(account, attrs)
    type = EquipmentType.where(account_id: account.id).where(delivery_vehicle: true).find(attrs[:equipment_type_id])
    contact = owner_contact(account)
    CustomerAsset.create!(account: account, contact: contact, organization_id: contact.organization_id, equipment_type: type,
                          name: attrs[:name].presence || type.name, identifier: attrs[:identifier],
                          brand: attrs[:brand], model: attrs[:model], default_driver_id: attrs[:default_driver_id].presence)
  end

  def create_driver!(account, attrs)
    org_id = account.internal_org_ids.first
    raise ArgumentError, I18n.t('route_sales.errors.no_internal_org') unless org_id

    account.contacts.create!(name: attrs[:name], phone_number: attrs[:phone_number].presence, organization_id: org_id,
                             custom_attributes: { 'puesto' => DRIVER })
  end
end
