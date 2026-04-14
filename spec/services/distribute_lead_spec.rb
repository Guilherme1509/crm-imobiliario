require 'rails_helper'

RSpec.describe DistributeLead do
  let(:company) { create(:company) }
  let(:seller)  { create(:seller, company: company) }
  let(:lead)    { create(:lead, company: company, seller: nil, stage: 'novo') }

  let!(:queue) do
    q = company.distribution_queues.create!(
      name: "Fila Principal",
      priority: 1,
      active: true,
      rules: {}
    )
    QueueSeller.create!(distribution_queue: q, seller: seller, active: true)
    q
  end

  before do
    # Garante empresa com horário comercial aberto
    company.update!(business_hours: {
      "mon" => { "active" => true, "start" => "00:00", "end" => "23:59" },
      "tue" => { "active" => true, "start" => "00:00", "end" => "23:59" },
      "wed" => { "active" => true, "start" => "00:00", "end" => "23:59" },
      "thu" => { "active" => true, "start" => "00:00", "end" => "23:59" },
      "fri" => { "active" => true, "start" => "00:00", "end" => "23:59" },
      "sat" => { "active" => true, "start" => "00:00", "end" => "23:59" },
      "sun" => { "active" => true, "start" => "00:00", "end" => "23:59" }
    })
  end

  describe '.call' do
    context 'quando empresa está aberta e fila bate' do
      it 'distribui o lead para o seller' do
        result = described_class.call(lead)
        expect(result.success?).to be true
        expect(lead.reload.seller).to eq seller
        expect(lead.reload.stage).to eq 'em_atendimento'
      end

      it 'cria atividade de primeiro contato' do
        expect {
          described_class.call(lead)
        }.to change { Activity.count }.by(1)

        activity = Activity.last
        expect(activity.kind).to eq 'primeiro_contato'
        expect(activity.status).to eq 'pendente'
        expect(activity.seller).to eq seller
      end

      it 'cria LeadAudit com ação distribuido' do
        lead # força criação antes do bloco
        expect {
          described_class.call(lead)
        }.to change { LeadAudit.count }.by(1)

        audit = lead.lead_audits.where(action: 'distribuido').last
        expect(audit.action).to eq 'distribuido'
        expect(audit.seller).to eq seller
      end
    end

    context 'quando empresa está fechada' do
      before do
        company.update!(business_hours: {
          "mon" => { "active" => false },
          "tue" => { "active" => false },
          "wed" => { "active" => false },
          "thu" => { "active" => false },
          "fri" => { "active" => false },
          "sat" => { "active" => false },
          "sun" => { "active" => false }
        })
      end

      it 'envia para o bolsão' do
        result = described_class.call(lead)
        expect(result.success?).to be false
        expect(lead.reload.stage).to eq 'bolsao'
      end

      it 'cria LeadAudit enviado_bolsao' do
        described_class.call(lead)
        audit = lead.lead_audits.last
        expect(audit.action).to eq 'enviado_bolsao'
        expect(audit.description).to include 'horário de funcionamento'
      end
    end

    context 'quando nenhuma fila corresponde ao lead' do
      before do
        queue.update!(rules: { 'source' => 'facebook_leads' })
        lead.update!(source: 'manual')
      end

      it 'envia para o bolsão' do
        result = described_class.call(lead)
        expect(result.success?).to be false
        expect(lead.reload.stage).to eq 'bolsao'
      end
    end

    context 'quando fila não tem sellers ativos' do
      before do
        queue.queue_sellers.update_all(active: false)
      end

      it 'envia para o bolsão' do
        result = described_class.call(lead)
        expect(result.success?).to be false
        expect(lead.reload.stage).to eq 'bolsao'
      end
    end
  end
end
