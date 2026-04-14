require 'faker'

puts "Limpando dados anteriores..."
LeadAudit.delete_all
Message.delete_all
Activity.delete_all
LeadTag.delete_all
Lead.delete_all
Proposal.delete_all
QueueSeller.delete_all
DistributionQueue.delete_all
Tag.delete_all
LostReasonConfig.delete_all
LeadSourceIntegration.delete_all
PushSubscription.delete_all
Property.delete_all
Seller.delete_all
Company.delete_all

puts "Criando companies..."

companies = [
  Company.create!(
    name: "Equipe Fred Alpha",
    settings: { duplicate_check: true },
    business_hours: {
      "mon" => { "active" => true,  "start" => "08:00", "end" => "18:00" },
      "tue" => { "active" => true,  "start" => "08:00", "end" => "18:00" },
      "wed" => { "active" => true,  "start" => "08:00", "end" => "18:00" },
      "thu" => { "active" => true,  "start" => "08:00", "end" => "18:00" },
      "fri" => { "active" => true,  "start" => "08:00", "end" => "17:00" },
      "sat" => { "active" => true,  "start" => "09:00", "end" => "13:00" },
      "sun" => { "active" => false, "start" => "00:00", "end" => "00:00" }
    }
  ),
  Company.create!(
    name: "Equipe Fred Beta",
    settings: { duplicate_check: true },
    business_hours: {
      "mon" => { "active" => true,  "start" => "09:00", "end" => "19:00" },
      "tue" => { "active" => true,  "start" => "09:00", "end" => "19:00" },
      "wed" => { "active" => true,  "start" => "09:00", "end" => "19:00" },
      "thu" => { "active" => true,  "start" => "09:00", "end" => "19:00" },
      "fri" => { "active" => true,  "start" => "09:00", "end" => "18:00" },
      "sat" => { "active" => false, "start" => "00:00", "end" => "00:00" },
      "sun" => { "active" => false, "start" => "00:00", "end" => "00:00" }
    }
  )
]

puts "Criando sellers..."

sellers_per_company = {}

companies.each_with_index do |company, idx|
  prefix = idx == 0 ? "" : "b_"
  admin = Seller.create!(
    name:     "Administrador #{company.name}",
    username: "#{prefix}admin",
    email:    "#{prefix}admin@equipedfred.com.br",
    password: "password123",
    role:     "admin",
    active:   true,
    company:  company
  )

  seller_names = [
    ["João Silva",    "#{prefix}joao"],
    ["Maria Souza",   "#{prefix}maria"],
    ["Pedro Costa",   "#{prefix}pedro"],
    ["Ana Ferreira",  "#{prefix}ana"]
  ]

  team = [admin]
  seller_names.each do |name, uname|
    team << Seller.create!(
      name:     name,
      username: uname,
      email:    "#{uname}@equipedfred.com.br",
      password: "password123",
      role:     "seller",
      active:   true,
      company:  company
    )
  end

  sellers_per_company[company.id] = team
end

puts "Criando properties..."

property_kinds  = %w[apartamento casa terreno comercial loteamento]
neighborhoods   = ["Bosque do Carmo", "Jardim Europa", "Vila Nova", "Centro",
                   "Setor Bueno", "Alphaville", "Goiânia 2"]

companies.each do |company|
  15.times do |i|
    kind  = property_kinds.sample
    rooms = %w[apartamento casa].include?(kind) ? rand(1..4) : nil
    Property.create!(
      code:         "IMO-#{company.id}-#{(i + 1).to_s.rjust(3, '0')}",
      title:        "#{kind.capitalize} #{['à venda', 'para alugar'].sample} no #{neighborhoods.sample}",
      kind:         kind,
      rooms:        rooms,
      price:        (rand(150_000..1_500_000) / 1000.0 * 1000).round(2),
      neighborhood: neighborhoods.sample,
      area:         rand(40..500).to_f,
      parking:      rand(0..3),
      company:      company
    )
  end
end

puts "Criando tags..."

tag_configs = [
  { name: "Quente",      color: "#C0392B" },
  { name: "Frio",        color: "#1A5276" },
  { name: "VIP",         color: "#8B1A2F" },
  { name: "Qualificado", color: "#2E7D4F" },
  { name: "Sem contato", color: "#8A5060" }
]

tags_per_company = {}
companies.each do |company|
  tags_per_company[company.id] = tag_configs.map do |cfg|
    Tag.create!(name: cfg[:name], color: cfg[:color], company: company)
  end
end

puts "Criando motivos de arquivamento..."

lost_reasons = ["Sem interesse", "Comprou outro", "Sem resposta", "Fora do perfil", "Valor alto"]
companies.each do |company|
  lost_reasons.each { |r| LostReasonConfig.create!(name: r, company: company) }
end

puts "Criando filas de distribuição..."

companies.each do |company|
  sellers = sellers_per_company[company.id].select { |s| s.role == 'seller' }

  queues = [
    DistributionQueue.create!(
      name:    "Fila Facebook",
      priority: 1, active: true,
      rules:   { "source" => "facebook_leads", "form_name" => "" },
      company: company
    ),
    DistributionQueue.create!(
      name:    "Fila Instagram",
      priority: 2, active: true,
      rules:   { "source" => "instagram_leads", "form_name" => "" },
      company: company
    ),
    DistributionQueue.create!(
      name:    "Fila Geral",
      priority: 3, active: true,
      rules:   {},
      company: company
    )
  ]

  queues.each do |queue|
    sellers.each do |seller|
      QueueSeller.create!(distribution_queue: queue, seller: seller, active: true)
    end
  end
end

puts "Criando leads (80 por company)..."

stages         = %w[novo em_atendimento visita_agendada proposta fechado arquivado bolsao]
sources        = %w[facebook_leads instagram_leads whatsapp importado manual]
interest_types = %w[venda aluguel indefinido]
first_names    = %w[Carlos Beatriz Rafael Fernanda Lucas Juliana Marcelo Camila Rodrigo
                    Patrícia Thiago Amanda Bruno Larissa Felipe Aline Eduardo Renata]
last_names     = %w[Silva Santos Oliveira Pereira Costa Souza Lima Alves Ferreira Rodrigues
                    Nascimento Barbosa Carvalho Martins Ribeiro Cruz Moreira Cavalcanti]
activity_kinds = %w[primeiro_contato retorno visita proposta outro]

companies.each do |company|
  sellers    = sellers_per_company[company.id]
  properties = company.properties.to_a
  tags       = tags_per_company[company.id]

  80.times do
    stage    = stages.sample
    seller   = sellers.sample
    received = rand(60).days.ago
    name     = "#{first_names.sample} #{last_names.sample}"
    phone    = "#{[61, 62, 11, 21, 31].sample}9#{rand(10_000_000..99_999_999)}"

    lead = Lead.create!(
      name:                name,
      phone:               phone,
      email:               "#{name.parameterize}#{rand(100)}@email.com",
      stage:               stage,
      source:              sources.sample,
      interest_type:       interest_types.sample,
      value:               %w[proposta fechado].include?(stage) ? rand(200_000..900_000).to_f : nil,
      metadata:            { form_name: ["BOSQUE DO CARMO", "JARDIM EUROPA", "DIRETO"].sample },
      is_favorite:         [true, false, false, false].sample,
      received_at:         received,
      last_interaction_at: stage == 'novo' ? nil : received + rand(1..48).hours,
      archived_at:         stage == 'arquivado' ? received + rand(1..5).days : nil,
      archive_reason:      stage == 'arquivado' ? "Sem interesse" : nil,
      seller:              seller,
      company:             company,
      property:            [nil, properties.sample].sample
    )

    # Tags
    rand(0..2).times { LeadTag.find_or_create_by(lead: lead, tag: tags.sample) }

    # Mensagens
    rand(2..3).times do |j|
      direction = j == 0 ? 'in' : %w[out in].sample
      Message.create!(
        body:      j == 0 ? "Olá, tenho interesse em um imóvel." : Faker::Lorem.sentence(word_count: 8),
        direction: direction,
        source:    lead.source || 'manual',
        sent_at:   received + (j * 2).hours,
        lead:      lead,
        seller:    direction == 'out' ? seller : nil
      )
    end

    # Atividades
    rand(1..2).times do
      status = %w[pendente concluida].sample
      Activity.create!(
        kind:         activity_kinds.sample,
        status:       status,
        scheduled_at: received + rand(1..7).days,
        completed_at: status == 'concluida' ? received + rand(1..3).days : nil,
        notes:        Faker::Lorem.sentence(word_count: 6),
        lead:         lead,
        seller:       seller
      )
    end
  end
end

puts "\n✓ Seeds concluídos!"
puts "  Companies:  #{Company.count}"
puts "  Sellers:    #{Seller.count}"
puts "  Properties: #{Property.count}"
puts "  Leads:      #{Lead.count}"
puts "  Messages:   #{Message.count}"
puts "  Activities: #{Activity.count}"
puts "\n  Login admin: username=admin  /  password=password123"
puts "  Login admin Beta: username=b_admin  /  password=password123"
