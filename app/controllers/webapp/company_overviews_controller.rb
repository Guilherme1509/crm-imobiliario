class Webapp::CompanyOverviewsController < Webapp::BaseController
  before_action :require_manager!

  def index
    @period   = params[:period] || "mes"
    @overview = Rails.cache.fetch(cache_key, expires_in: 10.minutes) { build_overview }
    @sellers  = current_company.sellers.active.order(:name)
  end

  def congratulate
    seller  = current_company.sellers.find(params[:seller_id])
    message = params[:message].presence || "Parabéns pelo excelente desempenho! Continue assim!"

    Notification.create!(
      seller:  seller,
      company: current_company,
      title:   "Parabéns! 🏆",
      body:    message
    )

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "congratulate_#{seller.id}",
          partial: "webapp/company_overviews/congratulate_success",
          locals:  { seller: seller }
        )
      end
      format.html do
        redirect_back fallback_location: webapp_company_overviews_path,
                      notice: "Parabéns enviado para #{seller.name}!"
      end
    end
  end

  private

  def require_manager!
    return if current_seller.role.in?(%w[admin manager])

    redirect_to webapp_leads_path, alert: "Acesso restrito a gestores."
  end

  def cache_key
    "overview:#{current_company.id}:#{@period}:#{Date.today}"
  end

  def date_range
    case @period
    when "semana" then 1.week.ago.beginning_of_day..Time.current.end_of_day
    when "mes"    then 1.month.ago.beginning_of_day..Time.current.end_of_day
    when "90d"    then 90.days.ago.beginning_of_day..Time.current.end_of_day
    else               1.month.ago.beginning_of_day..Time.current.end_of_day
    end
  end

  def build_overview
    ranking = current_company.sellers.active.map do |seller|
      period_leads = seller.leads.where(received_at: date_range)
      total        = period_leads.count
      fechados     = period_leads.where(stage: "fechado").count
      conversion   = total > 0 ? (fechados.to_f / total * 100).round(1) : 0
      { seller: seller, total: total, fechados: fechados, conversion: conversion }
    end.sort_by { |r| -r[:fechados] }

    alerts = []

    sem_contato = current_company.leads.ativo
                                 .where(last_interaction_at: nil)
                                 .where("received_at < ?", 24.hours.ago).count
    if sem_contato > 0
      alerts << { type: "danger", icon: "fa-exclamation-triangle",
                  message: "#{sem_contato} lead(s) sem contato há mais de 24h",
                  link: webapp_leads_path }
    end

    bolsao_count = current_company.leads.bolsao.count
    if bolsao_count > 0
      alerts << { type: "warning", icon: "fa-inbox",
                  message: "#{bolsao_count} lead(s) no Bolsão sem responsável",
                  link: webapp_bucket_leads_path }
    end

    overdue = Activity.joins(:lead)
                      .where(leads: { company_id: current_company.id })
                      .where(status: "atrasada").count
    if overdue > 0
      alerts << { type: "warning", icon: "fa-clock",
                  message: "#{overdue} atividade(s) atrasada(s)",
                  link: webapp_leads_path }
    end

    { ranking: ranking, alerts: alerts, heatmap: build_heatmap }
  end

  def build_heatmap
    data = Hash.new(0)
    current_company.leads.where(received_at: 30.days.ago..Time.current)
                   .pluck(:received_at).each do |ts|
      next unless ts
      data[[ts.wday, ts.hour]] += 1
    end
    max = data.values.max || 1
    { data: data.transform_values { |v| (v.to_f / max * 100).round }, max: max }
  end
end
