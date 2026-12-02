# CrmZeus O1 — ciudades: búsqueda para el selector (como el de CRMZeus, por las primeras
# letras) y alta al vuelo desde el formulario de la organización.
#
#   GET  /crm/cities   ?q= &state_id=
#   POST /crm/cities   { city: { name, state_id } }
class Api::V1::Accounts::Crm::CitiesController < Api::V1::Accounts::Crm::BaseController
  LIMIT = 30

  # Migración CRM Zeus F3: también desde los domicilios de la organización de Clientes.
  skip_before_action :check_sales_access
  before_action -> { render_access_denied unless access_grant.allowed?(:sales) || access_grant.allowed?(:clients) }
  before_action -> { render_access_denied unless access_grant.writable?(:sales) || access_grant.writable?(:clients) },
                only: %i[create]

  def index
    scope = cities.includes(state: :country).order(:name).limit(LIMIT)
    scope = scope.where(state_id: params[:state_id]) if params[:state_id].present?
    scope = scope.where('crm_cities.name ILIKE ?', "#{CrmCity.sanitize_sql_like(params[:q].to_s.strip)}%") if params[:q].present?
    render json: { cities: scope.map { |city| Crm::CatalogJson.city(city) } }
  end

  def create
    state = CrmState.where(account_id: Current.account.id).find(params.require(:city)[:state_id])
    city = state.cities.new(name: params[:city][:name])
    return render_errors(city) unless city.save

    render json: { city: Crm::CatalogJson.city(city) }, status: :created
  end

  private

  def cities
    CrmCity.where(account_id: Current.account.id)
  end
end
