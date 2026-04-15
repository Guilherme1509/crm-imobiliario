class Webapp::DashboardsController < Webapp::BaseController
  def index
    @period = params[:period] || 'mes'
    @seller_filter = current_seller.role.in?(%w[admin manager]) ? params[:seller_id] : current_seller.id

    @data = Rails.cache.fetch(cache_key, expires_in: 15.minutes) do
      build_dashboard_data
    end
  end

  private

  def cache_key
    "dashboard:#{current_company.id}:#{@seller_filter}:#{@period}:#{Date.today}"
  end

  def date_range
    case @period
    when 'hoje'   then Time.current.beginning_of_day..Time.current.end_of_day
    when 'semana' then 1.week.ago.beginning_of_day..Time.current.end_of_day
    when 'mes'    then 1.month.ago.beginning_of_day..Time.current.end_of_day
    when '90d'    then 90.days.ago.beginning_of_day..Time.current.end_of_day
    else               1.month.ago.beginning_of_day..Time.current.end_of_day
    end
  end

  def base_leads
    scope = current_company.leads
    scope = scope.where(seller_id: @seller_filter) if @seller_filter.present?
    scope.where(received_at: date_range)
  end

  def build_dashboard_data
    today_range = Time.current.beginning_of_day..Time.current.end_of_day
    yesterday   = Time.current.yesterday
    yesterday_range = yesterday.beginning_of_day..yesterday.end_of_day

    today_count     = current_company.leads.where(received_at: today_range).count
    yesterday_count = current_company.leads.where(received_at: yesterday_range).count

    total = base_leads.count
    fechados = base_leads.where(stage: 'fechado').count
    conversion = total > 0 ? (fechados.to_f / total * 100).round(1) : 0

    {
      leads_today:     today_count,
      leads_yesterday: yesterday_count,
      leads_today_trend: today_count >= yesterday_count ? 'up' : 'down',
      total_period:    total,
      fechados_period: fechados,
      conversion_rate: conversion,
      leads_by_stage:  base_leads.group(:stage).count,
      leads_by_source: base_leads.group(:source).count,
      activities_today: current_company_activities_today,
      seller_ranking:  build_seller_ranking
    }
  end

  def current_company_activities_today
    Activity.joins(:lead)
            .where(leads: { company_id: current_company.id })
            .where(status: %w[pendente atrasada])
            .where(scheduled_at: Time.current.beginning_of_day..Time.current.end_of_day + 1.day)
            .includes(:lead, :seller)
            .order(:scheduled_at)
            .limit(10)
  end

  def build_seller_ranking
    current_company.sellers.active.map do |s|
      period_leads = s.leads.where(received_at: date_range)
      {
        seller: s,
        total:  period_leads.count,
        fechados: period_leads.where(stage: 'fechado').count,
        conversion: period_leads.count > 0 ? (period_leads.where(stage: 'fechado').count.to_f / period_leads.count * 100).round(1) : 0
      }
    end.sort_by { |r| -r[:fechados] }
  end
end
