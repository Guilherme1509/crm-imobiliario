class Webapp::ReportsController < Webapp::BaseController
  def geral;             render plain: "Relatório Geral — em breve";           end
  def visits_and_closed; render plain: "Visitas e Fechados — em breve";        end
  def performance;       render plain: "Desempenho — em breve";                end
  def by_source;         render plain: "Por Origem — em breve";                end
  def by_type;           render plain: "Por Tipo — em breve";                  end
  def leads;             render plain: "Relatório Leads — em breve";           end
  def usage;             render plain: "Uso — em breve";                       end
  def by_property;       render plain: "Por Imóvel — em breve";                end
end
