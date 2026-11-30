/* global axios */
// Ajustes › Tu empresa (Plan-Organizador-Sectores): sector y capacidades de la cuenta.
import ApiClient from './ApiClient';

class BusinessProfileAPI extends ApiClient {
  constructor() {
    super('business_profile', { accountScoped: true });
  }

  show() {
    return axios.get(this.url);
  }

  // { sector?, capabilities?: { key: true | false | null }, sector_request? }
  save(data) {
    return axios.patch(this.url, data);
  }
}

export default new BusinessProfileAPI();
