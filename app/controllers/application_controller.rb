class ApplicationController < ActionController::Base
  before_action :track_visit
  before_action :set_visitor_data

  private

  def track_visit
    Visit.create(page_path: request.path, user_ip: request.remote_ip) unless request.path.start_with?('/assets')
  end

  def set_visitor_data
    # Debug output - check what's being stored in session
    Rails.logger.debug "DEBUG: Before setting - session[:last_visit_time] is #{session[:last_visit_time].inspect}"
    
    @last_visit = session[:last_visit_time]
    session[:last_visit_time] = Time.current
    
    @total_visits = Visit.count
    @page_visits = Visit.where(page_path: request.path).count
    @greeting = time_based_greeting
  end

  def time_based_greeting
    current_hour = Time.current.hour
    case current_hour
    when 5..11 then "Good morning!"
    when 12..16 then "Good afternoon!"
    when 17..20 then "Good evening!"
    else "Good night!"
    end
  end

  helper_method :time_ago_in_words_from_now
  def time_ago_in_words_from_now(time)
    unless time.is_a?(Time) || time.is_a?(ActiveSupport::TimeWithZone)
      Rails.logger.error "Invalid time format received: #{time.inspect}"
      return "never"
    end
    
    seconds_ago = (Time.current - time).to_i
    
    case
    when seconds_ago < 60 then "#{seconds_ago} seconds ago"
    when seconds_ago < 3600 then "#{seconds_ago / 60} minutes ago"
    when seconds_ago < 86400 then "#{seconds_ago / 3600} hours ago"
    else "#{seconds_ago / 86400} days ago"
    end
  rescue => e
    Rails.logger.error "Error in time_ago_in_words_from_now: #{e.message}"
    "recently"
  end
end