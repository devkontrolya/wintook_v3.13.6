# Ajustes › Portales › Portal del cliente: qué ve el cliente en su portal (cotizaciones, equipos), si puede abrir
# solicitudes y a qué Centro de ayuda liga.
class AddClientPortalToCaseSettings < ActiveRecord::Migration[7.0]
  def change
    add_column :case_settings, :client_portal, :jsonb, null: false, default: {}
  end
end
