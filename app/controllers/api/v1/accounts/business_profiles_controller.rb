# frozen_string_literal: true

# Ajustes › Tu empresa (Plan-Organizador-Sectores, Fase 0) — a qué se dedica la empresa (sector) y qué capacidades
# de Kontrolya tiene prendidas. Solo administradores.
#   GET   /business_profile   { sector, sectors: [...], capabilities: [{ key, name, role, on, source, locked, … }] }
#   PATCH /business_profile   { sector?, capabilities?: { key => true | false | null }, sector_request? }
#         Al cambiar de un sector a otro, lo que ya estaba prendido se queda (solo se suma); desde General se
#         acomoda a lo del sector nuevo.
#         null quita lo que decidió la empresa (vuelve a lo del sector). Las generales no se tocan (van para todos);
#         las base no se apagan; las que tienen bandera de Kontrolya apagada no se prenden.
class Api::V1::Accounts::BusinessProfilesController < Api::V1::Accounts::BaseController
  before_action :require_admin

  def show
    render json: Kontrolya::Capabilities.new(Current.account).as_json
  end

  def update
    attrs = Current.account.custom_attributes.to_h
    Current.account.update!(custom_attributes: attrs.merge(Kontrolya::Capabilities::KEY => profile_data(attrs)))
    render json: Kontrolya::Capabilities.new(Current.account.reload).as_json
  end

  private

  def profile_data(attrs)
    data = attrs[Kontrolya::Capabilities::KEY].to_h
    change_sector(data) if params.key?(:sector)
    data['capabilities'] = merged_overrides(data['capabilities'].to_h) if params.key?(:capabilities)
    data['sector_request'] = params[:sector_request].to_s.squish.first(500).presence if params.key?(:sector_request)
    data
  end

  # Lo que ya estaba prendido se queda (ver Kontrolya::Capabilities#carried_over).
  def change_sector(data)
    new_sector = sector_param
    kept = Current.account.capabilities.carried_over(new_sector)
    data['capabilities'] = data['capabilities'].to_h.merge(kept.index_with(true)) if kept.any?
    data['sector'] = new_sector
  end

  def sector_param
    key = params[:sector].to_s
    sector = Kontrolya::Capabilities::SECTORS[key]
    raise ActionController::BadRequest, 'sector' unless sector && sector['selectable']

    key
  end

  # Prender una capacidad prende también las que necesita (las generales ya van prendidas).
  def merged_overrides(current)
    current = current.slice(*Kontrolya::Capabilities.switchable_keys)
    changes = params.require(:capabilities).permit(Kontrolya::Capabilities.switchable_keys).to_h
    changes.each do |key, value|
      if value.nil? || value == ''
        current.delete(key)
      else
        on = ActiveModel::Type::Boolean.new.cast(value) == true
        current[key] = on
        (dependencies(key) & Kontrolya::Capabilities.switchable_keys).each { |dep| current[dep] = true } if on
      end
    end
    current
  end

  def dependencies(key, seen = [])
    Array(Kontrolya::Capabilities::CATALOG.dig(key, 'depends')).flat_map do |dep|
      seen.include?(dep) ? [] : [dep, *dependencies(dep, seen + [dep])]
    end
  end

  def require_admin
    render_access_denied unless access_grant.admin?
  end
end
