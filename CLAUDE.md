cat > CLAUDE.md << 'EOF'
# Equipe Fred CRM — Instruções para o Claude Code

## Sobre o projeto
CRM imobiliário proprietário da Equipe Fred, liderada por Matheus Almeida
(@diretorfred). Réplica funcional do C2S (Contact2Sale) com identidade visual
própria: vinho/bordeaux monocromático, premium e sofisticado.
Nunca mencionar "C2S" ou "Contact2Sale" em textos visíveis ao usuário.

## Stack tecnológica
- Ruby 3.3.1 / Rails 8.1
- PostgreSQL via Supabase (DATABASE_URL no .env)
- Bootstrap 5 + jQuery 3 + Font Awesome 6
- Hotwire: Turbo + Stimulus
- Redis + Sidekiq / ActionCable
- RSpec + FactoryBot + Faker

## Prefixo obrigatório de rotas
Todas as rotas ficam sob /webapp/

## ═══════════════════════════════════════
## IDENTIDADE VISUAL — EQUIPE FRED
## Paleta extraída da foto oficial do @diretorfred
## Monocromático Vinho / Bordeaux Premium
## ═══════════════════════════════════════

## Paleta de cores (CSS custom properties)

  /* Cores primárias da marca */
  --color-primary:          #8B1A2F;   /* vinho principal — cor da camisa */
  --color-primary-dark:     #6B0D20;   /* vinho escuro — hover de botões */
  --color-primary-deeper:   #7B0D2A;   /* fundo profundo — cor do backdrop da foto */
  --color-primary-light:    #A8243F;   /* vinho claro — elementos de destaque */
  --color-primary-muted:    #C4566A;   /* vinho rosado — bordas ativas, links */

  /* Fundo geral (inspirado no fundo da foto: vinho quase preto) */
  --color-bg-deep:          #2D0A14;   /* fundo mais escuro — body/sidebar */
  --color-bg-surface:       #3D1020;   /* fundo de cards e modais */
  --color-bg-elevated:      #4A1525;   /* hover, itens elevados */
  --color-border:           #5A1F2F;   /* bordas sutis */
  --color-border-light:     #6B2A3A;   /* bordas em hover/focus */

  /* Brilho suave (inspirado no halo branco atrás da cabeça na foto) */
  --color-glow:             rgba(255,255,255,0.06);  /* brilho sutil em elementos especiais */

  /* Texto */
  --color-text-primary:     #FFFFFF;   /* texto principal */
  --color-text-secondary:   #D4A0AC;   /* texto secundário — rosado claro */
  --color-text-muted:       #8A5060;   /* texto desabilitado/placeholder */

  /* Cores funcionais (mantêm semântica, harmonizadas com a paleta) */
  --color-success:          #2E7D4F;   /* verde escuro — negócio fechado */
  --color-success-light:    #3DAA6A;   /* verde claro — badges de sucesso */
  --color-warning:          #B8860B;   /* âmbar escuro — atenção */
  --color-warning-light:    #D4A017;   /* âmbar — badges de aviso */
  --color-danger:           #C0392B;   /* vermelho — atrasado, urgente */
  --color-info:             #1A5276;   /* azul escuro — informativo */


## Layout

### Sidebar (220px, fixed, height 100vh)
  Fundo:              var(--color-bg-deep)        → #2D0A14
  Borda direita:      1px solid var(--color-border) → #5A1F2F

  Logo "Equipe Fred":
    "Equipe":  font-weight 300, cor #D4A0AC, tamanho 0.85rem, uppercase, letter-spacing 3px
    "Fred":    font-weight 800, cor #FFFFFF, tamanho 1.8rem, display block
    Padding:   20px 16px
    Separador: linha 1px #5A1F2F abaixo do logo

  Item de menu padrão:
    Texto:     #8A5060
    Ícone:     #6B2A3A
    Padding:   10px 20px

  Item hover:
    Fundo:     var(--color-bg-elevated) → #4A1525
    Texto:     #D4A0AC
    Ícone:     #C4566A
    Transição: 0.15s ease

  Item ativo:
    Fundo:     rgba(139,26,47,0.4)
    Texto:     #FFFFFF
    Ícone:     #FFFFFF
    Borda esq: 3px solid #FFFFFF

### Navbar superior (60px, fixed, left 220px)
  Fundo:         var(--color-bg-surface) → #3D1020
  Borda inferior: 1px solid var(--color-border) → #5A1F2F

### Conteúdo principal
  Fundo:         var(--color-bg-deep) → #2D0A14
  Margin-left:   220px / Margin-top: 60px / Padding: 25px

### Cards (ibox)
  Fundo:         #3D1020
  Borda:         1px solid #5A1F2F
  Border-radius: 8px
  Sombra:        0 2px 12px rgba(0,0,0,0.5)

  ibox-title:
    Fundo:         #3D1020
    Borda inferior: 1px solid #5A1F2F
    Texto:          #FFFFFF, font-weight 600

### Botões
  Primário:
    Fundo:   #8B1A2F  |  Hover: #6B0D20
    Texto:   #FFFFFF  |  Border-radius: 6px

  Secundário/Default:
    Fundo:   #4A1525  |  Hover: #5A1F2F
    Texto:   #D4A0AC  |  Borda: 1px solid #6B2A3A

  Sucesso:   Fundo #2E7D4F  |  Hover: #245F3C
  Perigo:    Fundo #C0392B  |  Hover: #922B21
  Aviso:     Fundo #B8860B  |  Hover: #8A6309  |  Texto: #FFF

### Inputs e formulários
  Fundo:        #2D0A14
  Borda:        1px solid #5A1F2F
  Texto:        #FFFFFF
  Placeholder:  #6B2A3A
  Focus borda:  #A8243F
  Focus shadow: 0 0 0 3px rgba(139,26,47,0.35)
  Border-radius: 6px

### Tabelas
  Cabeçalho:   fundo #2D0A14, texto #8A5060, uppercase, 11px, letter-spacing 1px
  Linha:       borda-bottom 1px solid #3D1020
  Linha hover: fundo #3D1020
  Fundo base:  #2D0A14

### Badges
  "Não interagido":    borda 1px solid #C0392B, texto #C0392B, fundo transparente
  "NOVO":              fundo #8B1A2F, texto #FFFFFF
  Contagem leads:      fundo #8B1A2F, texto #FFFFFF, border-radius 12px, padding 2px 8px
  Bolsão (count):      fundo #2E7D4F, texto #FFFFFF
  Atividade atrasada:  texto #C0392B
  Atividade pendente:  fundo rgba(139,26,47,0.2), borda-left 3px solid #8B1A2F

### Lead card (borda esquerda por stage)
  novo:             #8B1A2F  (vinho primário)
  em_atendimento:   #A8243F  (vinho claro)
  visita_agendada:  #D4A017  (âmbar)
  proposta:         #1A5276  (azul)
  fechado:          #2E7D4F  (verde)
  arquivado:        #4A1525  (vinho muito escuro/cinza)
  bolsao:           #6B2A8A  (roxo escuro)
  Fundo card:       #3D1020
  Hover:            #4A1525

### Chat do lead
  Fundo área:        #2D0A14
  Balão IN:          fundo #3D1020, texto #D4A0AC, radius 0 10px 10px 10px
  Balão OUT:         fundo rgba(139,26,47,0.25), borda 1px solid #8B1A2F, texto #FFF, radius 10px 0 10px 10px
  Msg sistema:       texto #5A1F2F, centralizado, itálico, 12px
  Input envio:       fundo #3D1020, borda-top 1px solid #5A1F2F

### Tela de login
  Fundo body:   #2D0A14 (vinho profundo — igual ao fundo da foto)
  Card central: fundo #3D1020, borda 1px solid #5A1F2F, radius 12px, padding 40px
  Logo:
    "EQUIPE"  → uppercase, letter-spacing 4px, #D4A0AC, font-weight 300, 0.9rem
    "FRED"    → #FFFFFF, font-weight 800, 2.5rem, display block
  Subtítulo:    "Gestão de Leads", #6B2A3A, 0.85rem
  Botão login:  fundo #8B1A2F, hover #6B0D20, full-width, font-weight 600

### Kanban
  Fundo página:    #2D0A14
  Fundo coluna:    #3D1020
  Header coluna:   fundo #4A1525, texto branco bold
  Valor (R$):      texto #D4A0AC
  Card:            fundo #2D0A14, borda 1px solid #5A1F2F

### Gráficos (Chart.js)
  Cor principal:   #8B1A2F
  Cor secundária:  #A8243F
  Cor terciária:   #C4566A
  Fundo gráfico:   #3D1020
  Grid lines:      #5A1F2F
  Labels:          #D4A0AC

## Tipografia
  Fonte:      'Inter' (Google Fonts)