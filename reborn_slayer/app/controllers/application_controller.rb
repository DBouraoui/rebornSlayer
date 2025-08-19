class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception, unless: -> { request.format.json? || json_request? }
  
  helper_method :current_user, :logged_in?, :is_game_master?

  private

  # Version traditionnelle pour les pages web
  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  # Version JWT pour les API
  def authenticate_jwt_request
    header = request.headers['Authorization']
    header = header.split(' ').last if header && header.include?(' ')
    
    begin
      @decoded = JsonWebToken.decode(header)
      @current_user = User.find(@decoded[:user_id])
    rescue ActiveRecord::RecordNotFound => e
      render json: { error: 'Utilisateur non trouvé' }, status: :unauthorized
    rescue JWT::DecodeError => e
      render json: { error: 'Accès non autorisé' }, status: :unauthorized
    end
  end

  def logged_in?
    !!current_user
  end

  def is_game_master?
    logged_in? && current_user.is_game_master?
  end

  def require_login
    unless logged_in?
      respond_to do |format|
        format.html do
          flash[:alert] = "Vous devez être connecté pour accéder à cette page."
          redirect_to login_path
        end
        format.json { render json: { error: "Connexion requise" }, status: :unauthorized }
      end
    end
  end

  def require_game_master
    unless is_game_master?
      respond_to do |format|
        format.html do
          flash[:alert] = "Vous devez être un maître du jeu pour accéder à cette page."
          redirect_to root_path
        end
        format.json { render json: { error: "Accès refusé" }, status: :forbidden }
      end
    end
  end

  # Helper pour détecter si la requête attend une réponse JSON
  def json_request?
    request.headers['Accept']&.include?('application/json') || 
    request.headers['Content-Type']&.include?('application/json')
  end
end