require 'rails_helper'

RSpec.describe ArchiveLead do
  let(:company) { create(:company) }
  let(:seller)  { create(:seller, company: company) }
  let(:lead)    { create(:lead, company: company, seller: seller, stage: 'em_atendimento') }

  before do
    create(:activity, lead: lead, seller: seller, status: 'pendente')
    create(:activity, lead: lead, seller: seller, status: 'pendente')
  end

  describe '.call' do
    subject { described_class.call(lead, 'Sem interesse', seller) }

    it 'retorna success? true' do
      expect(subject.success?).to be true
    end

    it 'muda stage para arquivado' do
      subject
      expect(lead.reload.stage).to eq('arquivado')
    end

    it 'salva archive_reason' do
      subject
      expect(lead.reload.archive_reason).to eq('Sem interesse')
    end

    it 'salva archived_at' do
      subject
      expect(lead.reload.archived_at).to be_present
    end

    it 'cancela atividades pendentes' do
      subject
      lead.activities.reload.each do |a|
        expect(a.status).to eq('cancelada')
      end
    end

    it 'cria LeadAudit com action arquivado' do
      expect { subject }.to change { lead.lead_audits.count }.by(1)
      audit = lead.lead_audits.last
      expect(audit.action).to eq('arquivado')
      expect(audit.description).to include('Sem interesse')
    end
  end
end
