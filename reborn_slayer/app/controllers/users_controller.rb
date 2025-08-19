class UsersController < ApplicationController
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  before_action :require_login, only: [:show, :edit, :update, :destroy]
  before_action :authorize_user, only: [:edit, :update, :destroy]
  skip_before_action :verify_authenticity_token, only: [:create], if: -> { request.format.json? }

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    
    if @user.save
      respond_to do |format|
        format.html do
          session[:user_id] = @user.id
          redirect_to root_path, notice: "Compte créé avec succès !"
        end
        format.json do
          token = JsonWebToken.encode(user_id: @user.id)
          time = Time.now + 24.hours.to_i
          
          render json: {
            message: "Compte créé avec succès !",
            token: token,
            exp: time.strftime("%m-%d-%Y %H:%M"),
            user: {
              id: @user.id,
              username: @user.username,
              email: @user.email,
              is_game_master: @user.is_game_master
            }
          }, status: :created
        end
      end
    else
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def show
    respond_to do |format|
      format.html
      format.json { render json: @user }
    end
  end

  def edit
    
  end

  def update
    if @user.update(user_params)
      respond_to do |format|
        format.html { redirect_to @user, notice: "Profil mis à jour avec succès !" }
        format.json { render json: @user, status: :ok }
      end
    else
      respond_to do |format|
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @user.destroy
    
    respond_to do |format|
      format.html { redirect_to root_path, notice: "Compte supprimé avec succès !" }
      format.json { head :no_content }
    end
  end

  # GET /me - Route pour récupérer l'utilisateur courant via API
  def current_user_info
    # Pour les appels API JWT
    authorize_api_request
    
    render json: {
      user: {
        id: @current_user.id,
        username: @current_user.username,
        email: @current_user.email,
        is_game_master: @current_user.is_game_master
      }
    }, status: :ok
  end

  private

  def set_user
    @user = User.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    respond_to do |format|
      format.html do
        flash[:alert] = "Utilisateur non trouvé"
        redirect_to root_path
      end
      format.json { render json: { error: "Utilisateur non trouvé" }, status: :not_found }
    end
  end

  def user_params
    params.require(:user).permit(:username, :email, :password, :password_confirmation, :is_game_master)
  end

  def authorize_user
    unless current_user == @user || current_user&.is_game_master?
      respond_to do |format|
        format.html do
          flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."
          redirect_to root_path
        end
        format.json { render json: { error: "Non autorisé" }, status: :forbidden }
      end
    end
  end
end