# app/controllers/pnjs_controller.rb
class PnjsController < ApplicationController
  before_action :authenticate_jwt_request, if: -> { request.format.json? }
  before_action :require_login, unless: -> { request.format.json? }
  before_action :set_pnj, only: [:show, :edit, :update, :destroy]
  before_action :authorize_game_master

  # GET /pnjs
  def index
    @pnjs = Pnj.all.order(created_at: :desc)
    
    respond_to do |format|
      format.html
      format.json { render json: @pnjs }
    end
  end

  # GET /pnjs/1
  def show
    respond_to do |format|
      format.html
      format.json { render json: @pnj }
    end
  end

  # GET /pnjs/new
  def new
    @pnj = Pnj.new
  end

  # GET /pnjs/1/edit
  def edit
  end

  # POST /pnjs
  def create
    @pnj = Pnj.new(pnj_params)

    respond_to do |format|
      if @pnj.save
        format.html { redirect_to @pnj, notice: 'PNJ créé avec succès.' }
        format.json { render json: @pnj, status: :created }
      else
        format.html { render :new }
        format.json { render json: { errors: @pnj.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /pnjs/1
  def update
    respond_to do |format|
      if @pnj.update(pnj_params)
        format.html { redirect_to @pnj, notice: 'PNJ mis à jour avec succès.' }
        format.json { render json: @pnj, status: :ok }
      else
        format.html { render :edit }
        format.json { render json: { errors: @pnj.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /pnjs/1
  def destroy
    # Supprimer les fichiers associés avant de supprimer l'enregistrement
    if @pnj.avatar.present? && @pnj.avatar.start_with?('/uploads/')
      avatar_path = Rails.root.join('public', @pnj.avatar.sub(/^\//, ''))
      File.delete(avatar_path) if File.exist?(avatar_path)
    end
    
    if @pnj.model_path.present? && @pnj.model_path.start_with?('/uploads/')
      model_path = Rails.root.join('public', @pnj.model_path.sub(/^\//, ''))
      File.delete(model_path) if File.exist?(model_path)
    end
    
    @pnj.destroy
    respond_to do |format|
      format.html { redirect_to pnjs_path, notice: 'PNJ supprimé avec succès.' }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_pnj
      @pnj = Pnj.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      respond_to do |format|
        format.html { 
          flash[:alert] = "PNJ non trouvé."
          redirect_to pnjs_path
        }
        format.json { render json: { error: "PNJ non trouvé" }, status: :not_found }
      end
    end

    # Only allow a list of trusted parameters through.
    def pnj_params
      params_hash = params.require(:pnj).permit(
        :name, 
        :health, 
        :strength, 
        :level, 
        :description, 
        :special_attack, 
        :special_attack_description,
        :avatar,
        :selected_model,
        :visual_type,
        :model_upload
      )
      
      # Traiter selon le type visuel choisi
      case params[:pnj][:visual_type]
      when 'avatar'
        # Traiter l'avatar s'il est fourni
        if params[:pnj][:avatar].present? && params[:pnj][:avatar].is_a?(ActionDispatch::Http::UploadedFile)
          # Supprimer l'ancien avatar si nécessaire
          if @pnj&.avatar.present? && @pnj.avatar.start_with?('/uploads/')
            old_avatar_path = Rails.root.join('public', @pnj.avatar.sub(/^\//, ''))
            File.delete(old_avatar_path) if File.exist?(old_avatar_path)
          end
          
          # Créer un nom de fichier unique
          filename = "#{SecureRandom.uuid}_#{params[:pnj][:avatar].original_filename}"
          
          # Définir le chemin où sauvegarder le fichier
          filepath = Rails.root.join('public', 'uploads', 'pnjs', 'avatars', filename)
          
          # Créer le répertoire s'il n'existe pas
          FileUtils.mkdir_p(File.dirname(filepath))
          
          # Enregistrer le fichier
          File.open(filepath, 'wb') do |file|
            file.write(params[:pnj][:avatar].read)
          end
          
          # Stocker le chemin relatif dans la base de données
          params_hash[:avatar] = "/uploads/pnjs/avatars/#{filename}"
        end
        
        # Réinitialiser le chemin du modèle
        params_hash[:model_path] = nil
        
      when 'preset_model'
        # Si un modèle prédéfini est sélectionné
        if params[:pnj][:selected_model].present?
          params_hash[:model_path] = params[:pnj][:selected_model]
          
          # Supprimer l'ancien avatar s'il existe
          if @pnj&.avatar.present? && @pnj.avatar.start_with?('/uploads/')
            old_avatar_path = Rails.root.join('public', @pnj.avatar.sub(/^\//, ''))
            File.delete(old_avatar_path) if File.exist?(old_avatar_path)
          end
          
          # Réinitialiser l'avatar
          params_hash[:avatar] = nil
        end
        
      when 'custom_model'
        # Traiter le modèle 3D personnalisé s'il est fourni
        if params[:pnj][:model_upload].present? && params[:pnj][:model_upload].is_a?(ActionDispatch::Http::UploadedFile)
          # Supprimer l'ancien modèle personnalisé si nécessaire
          if @pnj&.model_path.present? && @pnj.model_path.start_with?('/uploads/')
            old_model_path = Rails.root.join('public', @pnj.model_path.sub(/^\//, ''))
            File.delete(old_model_path) if File.exist?(old_model_path)
          end
          
          # Créer un nom de fichier unique
          filename = "#{SecureRandom.uuid}_#{params[:pnj][:model_upload].original_filename}"
          
          # Définir le chemin où sauvegarder le fichier
          filepath = Rails.root.join('public', 'uploads', 'pnjs', 'models', filename)
          
          # Créer le répertoire s'il n'existe pas
          FileUtils.mkdir_p(File.dirname(filepath))
          
          # Enregistrer le fichier
          File.open(filepath, 'wb') do |file|
            file.write(params[:pnj][:model_upload].read)
          end
          
          # Stocker le chemin relatif dans la base de données
          params_hash[:model_path] = "/uploads/pnjs/models/#{filename}"
          
          # Supprimer l'ancien avatar s'il existe
          if @pnj&.avatar.present? && @pnj.avatar.start_with?('/uploads/')
            old_avatar_path = Rails.root.join('public', @pnj.avatar.sub(/^\//, ''))
            File.delete(old_avatar_path) if File.exist?(old_avatar_path)
          end
          
          # Réinitialiser l'avatar
          params_hash[:avatar] = nil
        end
      end
      
      # Nettoyer les paramètres temporaires
      params_hash.delete(:visual_type)
      params_hash.delete(:selected_model)
      params_hash.delete(:model_upload)
      
      params_hash
    end
    
    # Autoriser uniquement les maîtres du jeu
    def authorize_game_master
      unless current_user.is_game_master?
        respond_to do |format|
          format.html {
            flash[:alert] = "Seuls les maîtres du jeu peuvent gérer les PNJs."
            redirect_to root_path
          }
          format.json { render json: { error: "Accès refusé" }, status: :forbidden }
        end
      end
    end
end