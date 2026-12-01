# frozen_string_literal: true

# Catálogos › Flotilla (Venta en ruta y reparto): camiones (equipos de tu empresa de tipo «Vehículo de reparto») y
# choferes (contactos de tu empresa con puesto «chofer»). RouteSales::Fleet.
#   GET /fleet · POST /fleet/trucks · PATCH /fleet/trucks/:id { default_driver_id } · POST /fleet/drivers
class Api::V1::Accounts::FleetController < Api::V1::Accounts::BaseController
  include RouteSalesAccess

  before_action :require_manager

  def index
    account = Current.account
    render json: { trucks: RouteSales::Fleet.trucks(account).map { |t| truck_json(t) },
                   drivers: RouteSales::Fleet.drivers(account).map { |d| driver_json(d) },
                   vehicle_types: EquipmentType.where(account_id: account.id).where(delivery_vehicle: true).map { |t| { id: t.id, name: t.name } },
                   has_internal: account.internal_org_ids.any? }
  end

  def create_truck
    render json: { truck: truck_json(RouteSales::Fleet.create_truck!(Current.account, params.permit(:equipment_type_id, :name, :identifier,
                                                                                                    :brand, :model, :default_driver_id))) }
  rescue ArgumentError, ActiveRecord::RecordInvalid => e
    render_error(e)
  end

  def update_truck
    truck = RouteSales::Fleet.trucks(Current.account).find(params[:id])
    truck.update!(default_driver_id: params[:default_driver_id].presence)
    render json: { truck: truck_json(truck.reload) }
  end

  def create_driver
    driver = RouteSales::Fleet.create_driver!(Current.account, params.permit(:name, :phone_number))
    render json: { driver: driver_json(driver) }
  rescue ArgumentError, ActiveRecord::RecordInvalid => e
    render_error(e)
  end

  # «Cambiar liga»: la anterior deja de servir (perdió el celular o ya no trabaja aquí).
  def reset_link
    driver = RouteSales::Fleet.drivers(Current.account).find(params[:id])
    RouteSales::DriverLink.reset!(driver)
    render json: { driver: driver_json(driver.reload) }
  end

  private

  def driver_json(driver)
    { id: driver.id, name: driver.name, phone_number: driver.phone_number, link: RouteSales::DriverLink.url(driver) }
  end

  def truck_json(truck)
    { id: truck.id, name: truck.display_name, identifier: truck.identifier, type: truck.equipment_type&.name,
      meter_value: truck.meter_value&.to_f, default_driver_id: truck.default_driver_id, default_driver: truck.default_driver&.name }
  end
end
