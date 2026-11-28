# CrmZeus K0.1 — almacenes (ABC de master2 7aa2b335c; solo Administrador).
#
#   GET /crm/warehouses · POST /crm/warehouses · PATCH/DELETE /crm/warehouses/:id
class Api::V1::Accounts::Crm::WarehousesController < Api::V1::Accounts::Crm::CatalogBaseController
  def destroy
    return render json: { message: 'El almacén principal no se puede eliminar.' }, status: :unprocessable_entity if @record.is_default?

    super
  end

  private

  def relation
    Current.account.crm_warehouses
  end

  def record_params
    params.require(:warehouse).permit(:name, :short_name, :is_default, :active)
  end

  def record_json(record)
    Crm::CatalogJson.warehouse(record)
  end

  # Hasta K0.2 (almacén en la cotización) nada lo usa.
  def usage_count(_record)
    0
  end
end
