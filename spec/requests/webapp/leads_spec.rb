require 'rails_helper'

RSpec.describe "Webapp::Leads", type: :request do
  let(:company) { create(:company) }
  let(:seller)  { create(:seller, company: company) }

  def sign_in_seller
    post seller_session_path, params: {
      seller: { username: seller.username, password: 'password123' }
    }
  end

  describe 'sem autenticação' do
    it 'redireciona GET /webapp/leads para login' do
      get webapp_leads_path
      expect(response).to redirect_to(new_seller_session_path)
    end

    it 'redireciona POST /webapp/leads para login' do
      post webapp_leads_path, params: { lead: { name: 'Test', phone: '61999' } }
      expect(response).to redirect_to(new_seller_session_path)
    end
  end

  describe 'autenticado' do
    before { sign_in_seller }

    describe 'GET /webapp/leads' do
      it 'retorna 200' do
        get webapp_leads_path
        expect(response).to have_http_status(:ok)
      end

      it 'renderiza a view de leads' do
        create(:lead, company: company, seller: seller)
        get webapp_leads_path
        expect(response.body).to include('Leads')
      end

      it 'filtra por aba todos por padrão' do
        get webapp_leads_path
        expect(response).to have_http_status(:ok)
      end
    end

    describe 'POST /webapp/leads' do
      let(:valid_lead_params) do
        { lead: { name: 'Maria Teste', phone: '61988887777', source: 'manual', interest_type: 'venda' } }
      end

      before { allow(DistributeLeadJob).to receive(:perform_later) }

      it 'cria lead e redireciona para show' do
        expect {
          post webapp_leads_path, params: valid_lead_params
        }.to change { company.leads.count }.by(1)

        new_lead = company.leads.order(:created_at).last
        expect(response).to redirect_to(webapp_lead_path(new_lead))
      end

      it 'rejeita duplicata de telefone' do
        create(:lead, company: company, seller: seller, phone: '61988887777')
        expect {
          post webapp_leads_path, params: valid_lead_params
        }.not_to change { company.leads.count }

        expect(response).to redirect_to(webapp_leads_path)
      end
    end

    describe 'PATCH /webapp/leads/:id/archive' do
      let(:lead) { create(:lead, company: company, seller: seller, stage: 'em_atendimento') }

      it 'arquiva o lead e redireciona para index' do
        patch archive_webapp_lead_path(lead), params: { archive_reason: 'Sem interesse' }
        expect(lead.reload.stage).to eq('arquivado')
        expect(response).to redirect_to(webapp_leads_path)
      end
    end
  end
end
