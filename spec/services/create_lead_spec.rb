require 'rails_helper'

RSpec.describe CreateLead do
  let(:company) { create(:company) }
  let(:seller)  { create(:seller, company: company) }

  let(:valid_params) do
    {
      name:    "João Silva",
      phone:   "61999000001",
      email:   "joao@test.com",
      source:  "manual",
      company: company
    }
  end

  before do
    allow(DistributeLeadJob).to receive(:perform_later)
  end

  describe '.call' do
    context 'com dados válidos' do
      it 'retorna success? true' do
        result = described_class.call(valid_params)
        expect(result.success?).to be true
      end

      it 'cria o lead com stage novo' do
        result = described_class.call(valid_params)
        expect(result.lead).to be_persisted
        expect(result.lead.stage).to eq('novo')
      end

      it 'normaliza o telefone removendo não-dígitos' do
        result = described_class.call(valid_params.merge(phone: '(61) 99900-0001'))
        expect(result.lead.phone).to eq('61999000001')
      end

      it 'cria mensagem inicial direction: in' do
        result = described_class.call(valid_params)
        msg = result.lead.messages.last
        expect(msg.direction).to eq('in')
        expect(msg.body).to include('manual')
      end

      it 'agenda DistributeLeadJob quando não há seller' do
        described_class.call(valid_params)
        expect(DistributeLeadJob).to have_received(:perform_later)
      end

      it 'não agenda DistributeLeadJob quando seller é fornecido' do
        described_class.call(valid_params.merge(seller_id: seller.id))
        expect(DistributeLeadJob).not_to have_received(:perform_later)
      end
    end

    context 'com telefone duplicado na mesma company' do
      before { create(:lead, company: company, phone: '61999000001', seller: seller) }

      it 'retorna success? false' do
        result = described_class.call(valid_params)
        expect(result.success?).to be false
      end

      it 'retorna mensagem de erro de duplicata' do
        result = described_class.call(valid_params)
        expect(result.errors).to include(match(/telefone/i))
      end

      it 'não cria o lead' do
        expect {
          described_class.call(valid_params)
        }.not_to change { Lead.count }
      end
    end

    context 'com telefone duplicado em company diferente' do
      let(:other_company) { create(:company) }
      before do
        other_seller = create(:seller, company: other_company)
        create(:lead, company: other_company, phone: '61999000001', seller: other_seller)
      end

      it 'permite criar o lead (telefones de companies diferentes)' do
        result = described_class.call(valid_params)
        expect(result.success?).to be true
      end
    end
  end
end
