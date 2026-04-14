require 'rails_helper'

RSpec.describe Lead, type: :model do
  describe 'validações' do
    it 'é válido com atributos corretos' do
      lead = build(:lead)
      expect(lead).to be_valid
    end

    it 'requer name' do
      lead = build(:lead, name: nil)
      expect(lead).not_to be_valid
      expect(lead.errors[:name]).to include("can't be blank")
    end

    it 'requer phone' do
      lead = build(:lead, phone: nil)
      expect(lead).not_to be_valid
      expect(lead.errors[:phone]).to include("can't be blank")
    end

    it 'requer company' do
      lead = build(:lead, company: nil)
      expect(lead).not_to be_valid
    end

    it 'valida inclusão de stage' do
      lead = build(:lead, stage: 'invalido')
      expect(lead).not_to be_valid
    end

    it 'aceita stages válidos' do
      Lead::STAGES.each do |stage|
        lead = build(:lead, stage: stage)
        expect(lead).to be_valid, "esperado válido para stage: #{stage}"
      end
    end
  end

  describe 'scopes' do
    let(:company) { create(:company) }
    let(:seller)  { create(:seller, company: company) }

    before do
      @novo           = create(:lead, company: company, seller: seller, stage: 'novo')
      @em_atendimento = create(:lead, company: company, seller: seller, stage: 'em_atendimento')
      @fechado        = create(:lead, company: company, seller: seller, stage: 'fechado')
      @arquivado      = create(:lead, company: company, seller: seller, stage: 'arquivado')
      @favorito       = create(:lead, company: company, seller: seller, stage: 'novo', is_favorite: true)
      @sem_interacao  = create(:lead, company: company, seller: seller, stage: 'novo', last_interaction_at: nil)
    end

    it 'scope novo retorna apenas leads novos' do
      expect(Lead.novo).to include(@novo, @favorito, @sem_interacao)
      expect(Lead.novo).not_to include(@em_atendimento, @fechado)
    end

    it 'scope em_atendimento retorna leads em atendimento' do
      expect(Lead.em_atendimento).to include(@em_atendimento)
      expect(Lead.em_atendimento).not_to include(@novo)
    end

    it 'scope ativo exclui arquivado e fechado' do
      ativos = Lead.ativo
      expect(ativos).to include(@novo, @em_atendimento)
      expect(ativos).not_to include(@fechado, @arquivado)
    end

    it 'scope favorito retorna apenas favoritos' do
      expect(Lead.favorito).to include(@favorito)
      expect(Lead.favorito).not_to include(@novo)
    end

    it 'scope nao_interagido retorna leads sem last_interaction_at' do
      expect(Lead.nao_interagido).to include(@sem_interacao)
    end
  end

  describe 'callbacks' do
    it 'cria LeadAudit após criação' do
      lead = nil
      expect {
        lead = create(:lead)
      }.to change { LeadAudit.count }.by(1)

      audit = lead.lead_audits.last
      expect(audit.action).to eq('criado')
      expect(audit.description).to include('Lead criado')
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:company) }
    it { is_expected.to belong_to(:seller).optional }
    it { is_expected.to have_many(:activities).dependent(:destroy) }
    it { is_expected.to have_many(:messages).dependent(:destroy) }
    it { is_expected.to have_many(:lead_audits).dependent(:destroy) }
  end
end
