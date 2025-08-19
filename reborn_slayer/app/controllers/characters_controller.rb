class CharactersController < ApplicationController
  before_action :authenticate_jwt_request, if: -> { request.format.json? }
  before_action :require_login, unless: -> { request.format.json? }
  before_action :set_character, only: [:show, :edit, :update, :destroy]
  before_action :authorize_character, only: [:edit, :update, :destroy]
  before_action :check_character_limit, only: [:new, :create]

  # GET /characters
  def index
    @characters = current_user.characters
    
    respond_to do |format|
      format.html
      format.json { render json: @characters }
    end
  end

  # GET /characters/1
  def show
    # Calculer toutes les stats avec bonus d'équipement
    @character_stats = {
      base: {
        health: @character.health,
        strength: @character.strength,
        defense: @character.defense,
        speed: @character.speed,
        super_attack_power: @character.super_attack_power
      },
      total: {
        health: @character.total_health,
        strength: @character.total_strength,
        defense: @character.total_defense,
        speed: @character.total_speed,
        super_attack_power: @character.total_super_attack_power
      },
      equipment_bonus: {
        health: @character.total_health - @character.health,
        strength: @character.total_strength - @character.strength,
        defense: @character.total_defense - @character.defense,
        speed: @character.total_speed - @character.speed,
        super_attack_power: @character.total_super_attack_power - @character.super_attack_power
      }
    }
    
    # Compétences disponibles et débloquées
    @available_abilities = @character.available_special_abilities
    @unlocked_abilities = @character.unlocked_abilities
    
    # Informations sur la classe
    @class_info = Character.class_base_stats[@character.class_type] || {}
    
    # Progression vers le niveau suivant
    @experience_info = {
      current: @character.experience,
      needed_for_next: @character.next_level_exp,
      progress_percentage: (@character.experience.to_f / @character.next_level_exp * 100).round(1)
    }
    
    respond_to do |format|
      format.html
      format.json { 
        render json: @character.as_json.merge(
          stats: @character_stats,
          abilities: {
            available: @available_abilities,
            unlocked: @unlocked_abilities
          },
          class_info: @class_info,
          experience_info: @experience_info
        )
      }
    end
  end

  # GET /characters/new
  def new
    @character = Character.new
    @class_stats = Character.class_base_stats
  end

  # GET /characters/1/edit
  def edit
    @class_stats = Character.class_base_stats
  end

  # POST /characters
  def create
    @character = current_user.characters.new(create_character_params)

    respond_to do |format|
      if @character.save
        format.html { redirect_to @character, notice: 'Personnage créé avec succès.' }
        format.json { render json: @character, status: :created }
      else
        format.html { 
          @class_stats = Character.class_base_stats
          render :new 
        }
        format.json { render json: { errors: @character.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /characters/1
  def update
    respond_to do |format|
      if @character.update(update_character_params)
        format.html { redirect_to @character, notice: 'Personnage mis à jour avec succès.' }
        format.json { render json: @character, status: :ok }
      else
        format.html { 
          @class_stats = Character.class_base_stats
          render :edit 
        }
        format.json { render json: { errors: @character.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /characters/1
  def destroy
    @character.destroy
    respond_to do |format|
      format.html { redirect_to characters_path, notice: 'Personnage supprimé avec succès.' }
      format.json { head :no_content }
    end
  end
  
  # GET /characters/:id/quests
  # Dans app/controllers/characters_controller.rb
# Remplacez votre méthode quests par celle-ci :

def quests
  # Si l'ID est fourni, utiliser ce personnage
  if params[:id].present?
    @character = Character.find(params[:id])
  # Si un character_id est fourni dans les paramètres de requête, l'utiliser
  elsif params[:character_id].present?
    @character = Character.find(params[:character_id])
  # Sinon, utiliser le premier personnage de l'utilisateur si possible
  elsif current_user.characters.any?
    @character = current_user.characters.first
  end
  
  # Si aucun personnage n'est trouvé ou accessible, afficher simplement la page sans @character
  if @character.present?
    # Vérifier que l'utilisateur est autorisé à voir ce personnage
    unless current_user == @character.user
      flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."
      redirect_to characters_path
      return
    end
    
    # AJOUT : Initialiser les stats du personnage (OBLIGATOIRE pour la vue)
    @character_stats = {
      base: {
        health: @character.health,
        strength: @character.strength,
        defense: @character.defense,
        speed: @character.speed,
        super_attack_power: @character.super_attack_power
      },
      total: {
        health: @character.total_health,
        strength: @character.total_strength,
        defense: @character.total_defense,
        speed: @character.total_speed,
        super_attack_power: @character.total_super_attack_power
      },
      equipment_bonus: {
        health: @character.total_health - @character.health,
        strength: @character.total_strength - @character.strength,
        defense: @character.total_defense - @character.defense,
        speed: @character.total_speed - @character.speed,
        super_attack_power: @character.total_super_attack_power - @character.super_attack_power
      }
    }
    
    # AJOUT : Informations sur l'expérience (OBLIGATOIRE pour la vue)
    @experience_info = {
      current: @character.experience,
      needed_for_next: @character.next_level_exp,
      progress_percentage: (@character.experience.to_f / @character.next_level_exp * 100).round(1)
    }
    
    # Compétences disponibles et débloquées
    @available_abilities = @character.available_special_abilities
    @unlocked_abilities = @character.unlocked_abilities
    
    # Charger les quêtes du personnage
    @quests_in_progress = @character.character_quests.where(status: 'in_progress').includes(:quest)
    @completed_quests = @character.character_quests.where(status: 'completed').includes(:quest)
    
    # Si un quest_id est fourni, charger les détails de la quête
    if params[:quest_id].present?
      @selected_quest = Quest.find(params[:quest_id])
      @character_quest = CharacterQuest.find_by(character: @character, quest: @selected_quest)
      
      if @character_quest.nil?
        flash[:alert] = "Ce personnage n'a pas encore accepté cette quête."
        redirect_to quests_character_path(@character)
        return
      end
      
      # Récupérer l'étape actuelle
      @current_step = @selected_quest.quest_steps.find_by(step_number: @character_quest.current_step)
      
      # Gérer le type d'étape
      case @current_step&.step_type
      when 'battle'
        handle_battle_step
      when 'riddle'
        handle_riddle_step
      end
    end
  end
  
  respond_to do |format|
    format.html
    format.json { render json: { 
      character: @character&.as_json(include: { inventory: { include: [:head_item, :weapon_item, :shield_item] } }),
      character_stats: @character_stats,
      quests_in_progress: @quests_in_progress || [], 
      completed_quests: @completed_quests || [] 
    } }
  end
end

  # GET /characters/:id/abilities
  def abilities
    @character = Character.find(params[:id])
    
    unless current_user == @character.user
      flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."
      redirect_to characters_path
      return
    end
    
    @available_abilities = @character.available_special_abilities
    @unlocked_abilities = @character.unlocked_abilities
    @class_info = Character.class_base_stats[@character.class_type] || {}
    
    respond_to do |format|
      format.html
      format.json { 
        render json: {
          character: @character,
          available_abilities: @available_abilities,
          unlocked_abilities: @unlocked_abilities,
          class_info: @class_info
        }
      }
    end
  end
  # POST /characters/:id/equip_item
  def equip_item
    @character = Character.find(params[:id])
    
    unless current_user == @character.user
      render json: { success: false, error: "Non autorisé" }, status: :forbidden
      return
    end
    
    item = Item.find(params[:item_id])
    slot = params[:slot]
    
    # Vérifier que le personnage possède cet item
    unless @character.inventory&.inventory_items&.where(item: item)&.exists?
      render json: { success: false, error: "Vous ne possédez pas cet objet" }
      return
    end
    
    # Vérifier que le slot correspond au type d'item
    unless item.item_type == slot
      render json: { success: false, error: "Cet objet ne peut pas être équipé dans ce slot" }
      return
    end
    
    # Créer l'inventaire si il n'existe pas
    inventory = @character.inventory || @character.create_inventory
    
    # Équiper l'item selon le slot
    case slot
    when 'head'
      inventory.update(head_item: item)
    when 'weapon'
      inventory.update(weapon_item: item)
    when 'shield'
      inventory.update(shield_item: item)
    end
    
    render json: { success: true, message: "Objet équipé avec succès" }
  end
  
  # POST /characters/:id/unequip_item
  def unequip_item
    @character = Character.find(params[:id])
    
    unless current_user == @character.user
      render json: { success: false, error: "Non autorisé" }, status: :forbidden
      return
    end
    
    slot = params[:slot]
    inventory = @character.inventory
    
    if inventory
      case slot
      when 'head'
        inventory.update(head_item: nil)
      when 'weapon'
        inventory.update(weapon_item: nil)
      when 'shield'
        inventory.update(shield_item: nil)
      end
    end
    
    render json: { success: true, message: "Objet déséquipé avec succès" }
  end
  
  # POST /characters/:id/unequip_all
  def unequip_all
    @character = Character.find(params[:id])
    
    unless current_user == @character.user
      render json: { success: false, error: "Non autorisé" }, status: :forbidden
      return
    end
    
    inventory = @character.inventory
    
    if inventory
      inventory.update(
        head_item: nil,
        weapon_item: nil,
        shield_item: nil
      )
    end
    
    render json: { success: true, message: "Tous les objets ont été déséquipés" }
  end
  private
    # Gestion des combats dans les étapes de quête
    def handle_battle_step
      if @current_step.pnj.present?
        # Vérifier si le combat existe déjà
        @battle = Battle.find_by(character: @character, pnj: @current_step.pnj, is_finished: false)
        
        # S'il n'y a pas de combat en cours, en créer un nouveau
        if @battle.nil?
          @battle = Battle.create(
            character: @character,
            pnj: @current_step.pnj,
            is_finished: false
          )
        end
        
        # Rediriger vers la page de combat
        redirect_to battle_path(@battle)
      end
    end
    
    # Gestion des énigmes dans les étapes de quête
    def handle_riddle_step
      if @current_step.riddle.present?
        @riddle = @current_step.riddle
        # Afficher l'énigme dans la vue, pas besoin de redirection
      end
    end

    # Use callbacks to share common setup or constraints between actions.
    def set_character
      @character = Character.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      respond_to do |format|
        format.html { 
          flash[:alert] = "Personnage non trouvé."
          redirect_to characters_path
        }
        format.json { render json: { error: "Personnage non trouvé" }, status: :not_found }
      end
    end

    # Paramètres pour la création d'un nouveau personnage - exclut les stats qui sont auto-générées
    def create_character_params
      params_hash = params.require(:character).permit(:name, :class_type, :avatar)
      process_avatar(params_hash)
    end

    # Paramètres pour la mise à jour d'un personnage - inclut toutes les stats
    def update_character_params
      params_hash = params.require(:character).permit(
        :name, :class_type, :level, :experience, :next_level_exp,
        :health, :strength, :defense, :speed, :super_attack_power,
        :available_points, :money, :avatar
      )
      process_avatar(params_hash)
    end

    # Traiter l'avatar de manière centralisée
    def process_avatar(params_hash)
      if params[:character][:avatar].present? && params[:character][:avatar].is_a?(ActionDispatch::Http::UploadedFile)
        # Créer un nom de fichier unique
        filename = "#{SecureRandom.uuid}_#{params[:character][:avatar].original_filename}"
        
        # Définir le chemin où sauvegarder le fichier
        filepath = Rails.root.join('public', 'uploads', 'avatars', filename)
        
        # Créer le répertoire s'il n'existe pas
        FileUtils.mkdir_p(File.dirname(filepath))
        
        # Enregistrer le fichier
        File.open(filepath, 'wb') do |file|
          file.write(params[:character][:avatar].read)
        end
        
        # Stocker le chemin relatif dans la base de données
        params_hash[:avatar] = "/uploads/avatars/#{filename}"
      end
      
      params_hash
    end

    # Vérifier que l'utilisateur est autorisé à modifier ce personnage
    def authorize_character
      unless current_user == @character.user
        respond_to do |format|
          format.html {
            flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."
            redirect_to characters_path
          }
          format.json { render json: { error: "Non autorisé" }, status: :forbidden }
        end
      end
    end

    # Vérifier que l'utilisateur n'a pas déjà 3 personnages
    def check_character_limit
      if current_user.characters.count >= 3
        respond_to do |format|
          format.html {
            flash[:alert] = "Vous avez atteint la limite de 3 personnages."
            redirect_to characters_path
          }
          format.json { render json: { error: "Limite de 3 personnages atteinte" }, status: :forbidden }
        end
      end
    end
end