class QuestsController < ApplicationController
  before_action :authenticate_jwt_request, if: -> { request.format.json? }
  before_action :require_login, unless: -> { request.format.json? }
  before_action :set_quest, only: [:show, :edit, :update, :destroy, :accept, :advance_step]
  before_action :authorize_game_master, only: [:new, :create, :edit, :update, :destroy]

  # GET /quests
  def index
    @quests = Quest.all.order(created_at: :desc)
    
    respond_to do |format|
      format.html
      format.json { render json: @quests }
    end
  end

  # GET /quests/1
  def show
    @quest_steps = @quest.quest_steps.order(step_number: :asc)
    @quest_rewards = @quest.quest_rewards.includes(:item)
    
    respond_to do |format|
      format.html
      format.json { render json: @quest.to_json(include: [:quest_steps, :quest_rewards]) }
    end
  end

  # GET /quests/new
  def new
    @quest = Quest.new
    @quest.quest_steps.build(step_number: 1, step_type: 'normal')
    @quest.quest_rewards.build
    @items = Item.all
  end

  # GET /quests/1/edit
  def edit
    # S'assurer qu'il y a au moins une étape
    @quest.quest_steps.build(step_number: @quest.quest_steps.size + 1, step_type: 'normal') if @quest.quest_steps.empty?
    
    # S'assurer qu'il y a au moins une récompense
    @quest.quest_rewards.build if @quest.quest_rewards.empty?
    
    @items = Item.all
  end

  # POST /quests
  def create
    @quest = Quest.new(quest_params)
    @quest.creator = current_user
 # LIGNES DE DEBUG TEMPORAIRES
 Rails.logger.info "=== DEBUG CREATE QUEST ==="
 Rails.logger.info "Quest params: #{quest_params.inspect}"
 Rails.logger.info "Quest steps after creation: #{@quest.quest_steps.inspect}"
 Rails.logger.info "=============================="
    respond_to do |format|
      if @quest.save
        format.html { redirect_to @quest, notice: 'Quête créée avec succès.' }
        format.json { render json: @quest, status: :created }
      else
        @items = Item.all
        format.html { render :new }
        format.json { render json: { errors: @quest.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /quests/1
  def update
    respond_to do |format|
      if @quest.update(quest_params)
        format.html { redirect_to @quest, notice: 'Quête mise à jour avec succès.' }
        format.json { render json: @quest, status: :ok }
      else
        @items = Item.all
        format.html { render :edit }
        format.json { render json: { errors: @quest.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /quests/1
  def destroy
    @quest.destroy
    respond_to do |format|
      format.html { redirect_to quests_path, notice: 'Quête supprimée avec succès.' }
      format.json { head :no_content }
    end
  end
  
 # POST /quests/1/accept/:character_id
def accept
  @character = Character.find(params[:character_id])
  
  # Vérifier que le personnage appartient à l'utilisateur actuel
  unless @character.user == current_user
    respond_to do |format|
      format.html { 
        flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."
        redirect_to quests_path
      }
      format.json { render json: { error: "Non autorisé" }, status: :forbidden }
    end
    return
  end
  
  # Vérifier si le personnage a le niveau requis
  if @quest.level_requirement.present? && @character.level < @quest.level_requirement
    respond_to do |format|
      format.html { 
        flash[:alert] = "Votre personnage n'a pas le niveau requis pour cette quête."
        redirect_to quest_path(@quest)
      }
      format.json { render json: { error: "Niveau insuffisant" }, status: :unprocessable_entity }
    end
    return
  end
  
  # Vérifier si le personnage a déjà cette quête
  existing_quest = CharacterQuest.find_by(character: @character, quest: @quest)
  
  if existing_quest
    if existing_quest.status == 'in_progress'
      respond_to do |format|
        format.html { 
          flash[:alert] = "Ce personnage a déjà cette quête en cours."
          redirect_to quest_path(@quest)
        }
        format.json { render json: { error: "Quête déjà en cours" }, status: :unprocessable_entity }
      end
      return
    elsif existing_quest.status == 'completed'
      if @quest.is_repeatable
        # Réinitialiser la quête existante au lieu de créer un nouvel enregistrement
        # D'abord, nettoyer les combats et énigmes de la quête précédente
        reset_quest_progress(@character, @quest)
        
        if existing_quest.update(
          status: 'in_progress',
          current_step: 1
        )
          respond_to do |format|
            format.html { redirect_to quests_character_path(current_user.characters.first), notice: "Quête redémarrée avec succès !" }
            format.json { render json: existing_quest, status: :ok }
          end
          return
        else
          respond_to do |format|
            format.html { 
              flash[:alert] = "Erreur lors du redémarrage de la quête: #{existing_quest.errors.full_messages.join(', ')}"
              redirect_to quest_path(@quest)
            }
            format.json { render json: { errors: existing_quest.errors.full_messages }, status: :unprocessable_entity }
          end
          return
        end
      else
        respond_to do |format|
          format.html { 
            flash[:alert] = "Cette quête n'est pas répétable."
            redirect_to quest_path(@quest)
          }
          format.json { render json: { error: "Quête déjà terminée et non répétable" }, status: :unprocessable_entity }
        end
        return
      end
    end
  end
  
  # Créer une nouvelle relation entre le personnage et la quête (seulement s'il n'en existe pas)
  character_quest = CharacterQuest.new(
    character: @character,
    quest: @quest,
    status: 'in_progress',
    current_step: 1
  )
  
  if character_quest.save
    respond_to do |format|
      format.html { redirect_to character_path(@character), notice: 'Quête acceptée avec succès.' }
      format.json { render json: character_quest, status: :created }
    end
  else
    respond_to do |format|
      format.html { 
        flash[:alert] = "Erreur lors de l'acceptation de la quête: #{character_quest.errors.full_messages.join(', ')}"
        redirect_to quest_path(@quest)
      }
      format.json { render json: { errors: character_quest.errors.full_messages }, status: :unprocessable_entity }
    end
  end
rescue ActiveRecord::RecordInvalid => e
  respond_to do |format|
    format.html { 
      flash[:alert] = "Erreur lors de l'acceptation de la quête: #{e.message}"
      redirect_to quest_path(@quest)
    }
    format.json { render json: { error: e.message }, status: :unprocessable_entity }
  end
end
  # Méthode pour remettre à zéro les progrès d'une quête répétable
def reset_quest_progress(character, quest)
  # Récupérer toutes les étapes de la quête
  quest_steps = quest.quest_steps
  
  # Pour chaque étape de combat, supprimer les combats associés
  quest_steps.where(step_type: 'battle').each do |step|
    if step.pnj.present?
      # Supprimer tous les combats entre ce personnage et ce PNJ
      battles_to_remove = Battle.where(
        character_id: character.id,
        pnj_id: step.pnj.id
      )
      battles_to_remove.destroy_all
    end
  end
  
  # Remettre à zéro le flag battle_completed dans character_quests
  character_quest = CharacterQuest.find_by(character: character, quest: quest)
  if character_quest
    character_quest.update(battle_completed: false)
  end
  
  # Pour les énigmes, elles seront automatiquement rejouées car votre système
  # vérifie les réponses à chaque fois dans advance_step
  # Pas besoin de supprimer quoi que ce soit pour les énigmes
end
# POST /quests/1/advance/:character_id
def advance_step
  @character = Character.find(params[:character_id])
  @character_quest = CharacterQuest.find_by(character: @character, quest: @quest)
  
  # Vérifier que le personnage appartient à l'utilisateur actuel
  unless @character.user == current_user
    respond_to do |format|
      format.html { 
        flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."
        redirect_to character_path(@character)
      }
      format.json { render json: { error: "Non autorisé" }, status: :forbidden }
    end
    return
  end
  
  # Vérifier que la quête est en cours
  unless @character_quest && @character_quest.status == 'in_progress'
    respond_to do |format|
      format.html { 
        flash[:alert] = "Cette quête n'est pas en cours pour ce personnage."
        redirect_to character_path(@character)
      }
      format.json { render json: { error: "Quête non active" }, status: :unprocessable_entity }
    end
    return
  end
  
  # Obtenir l'étape actuelle et la suivante
  current_step_number = @character_quest.current_step
  current_step = @quest.quest_steps.find_by(step_number: current_step_number)
  next_step = @quest.quest_steps.find_by(step_number: current_step_number + 1)
  
  # Vérifier le type d'étape actuelle et si elle a été complétée
  step_completed = true  # Par défaut pour les étapes normales
  
  if current_step.step_type == 'battle' && current_step.pnj.present?
    # Vérifier si le combat a été gagné
    battle = Battle.find_by(character_id: @character.id, pnj_id: current_step.pnj.id, character_won: true)
    
    if battle.nil?
      # Si aucun combat gagné n'existe, créer un nouveau combat ou rediriger vers un combat existant
      existing_battle = Battle.find_by(character_id: @character.id, pnj_id: current_step.pnj.id, character_won: nil)
      
      if existing_battle.nil?
        # Créer un nouveau combat
        battle = Battle.create(
          character_id: @character.id,
          pnj_id: current_step.pnj.id,
          is_finished: false
        )
      else
        battle = existing_battle
      end
      
      step_completed = false
      
      # Rediriger vers le combat
      respond_to do |format|
        format.html { 
          redirect_to battle_path(battle), 
          alert: "Vous devez d'abord vaincre #{current_step.pnj.name} pour continuer la quête." 
        }
        format.json { render json: { battle_required: true, battle_id: battle.id }, status: :ok }
      end
      return
    end
  elsif current_step.step_type == 'riddle' && current_step.riddle.present?
    # Vérifier si l'énigme a été résolue
    riddle_answer = params[:answer]
    correct_answer = current_step.riddle.correct_answer
    
    if riddle_answer.nil?
      # Si aucune réponse n'est fournie, rediriger vers l'énigme
      step_completed = false
      respond_to do |format|
        format.html { 
          redirect_to riddle_path(current_step.riddle), 
          alert: "Vous devez d'abord résoudre cette énigme pour continuer la quête." 
        }
        format.json { render json: { riddle_required: true, riddle_id: current_step.riddle.id }, status: :ok }
      end
      return
    elsif riddle_answer.strip.downcase != correct_answer.strip.downcase
      step_completed = false
      respond_to do |format|
        format.html { 
          redirect_to riddle_path(current_step.riddle), 
          alert: "Votre réponse est incorrecte. Essayez encore !" 
        }
        format.json { render json: { incorrect_answer: true }, status: :unprocessable_entity }
      end
      return
    end
  end
  
  # Si l'étape n'est pas complétée, informer le joueur
  unless step_completed
    respond_to do |format|
      format.html { 
        flash[:alert] = "Vous devez d'abord compléter cette étape."
        redirect_to character_path(@character)
      }
      format.json { render json: { error: "Étape non complétée" }, status: :unprocessable_entity }
    end
    return
  end
  
  # Vérifier si c'est la dernière étape
  if next_step.nil?
    # Compléter la quête
    @character_quest.update(status: 'completed')
    
    # Variable pour stocker les messages de notification
    notice = 'Quête terminée ! '
    
    # Distribuer les récompenses - CODE CORRIGÉ ICI
    @quest.quest_rewards.each do |reward|
      if reward.experience_points.present? && reward.experience_points > 0
        # Sauvegarder le niveau actuel pour vérifier s'il y a montée de niveau
        old_level = @character.level
        
        # Ajouter les points d'expérience
        @character.experience = (@character.experience || 0) + reward.experience_points
        @character.save
        
        notice += "Vous avez gagné #{reward.experience_points} points d'expérience. "
        
        # Vérifier si le personnage monte de niveau
        if defined?(LevelService) && LevelService.respond_to?(:check_level_up)
          level_up = LevelService.check_level_up(@character)
          
          if level_up
            # Recharger le personnage pour obtenir les statistiques mises à jour
            @character.reload
            
            # Ajouter un message pour la montée de niveau
            level_up_notice = "Félicitations ! #{@character.name} est monté au niveau #{@character.level} !"
            notice += level_up_notice
            flash[:level_up] = level_up_notice
          end
        end
      end
      
      # NOUVELLE SECTION POUR L'OR
      if reward.money_reward.present? && reward.money_reward > 0
        @character.earn_money(reward.money_reward)
        notice += "Vous avez gagné #{reward.money_reward} pièces d'or ! 💰 "
      end
      
      if reward.item.present?
        # Ajouter l'item à l'inventaire du personnage
        # Trouver ou créer l'inventaire du personnage
        inventory = Inventory.find_or_create_by(character_id: @character.id)
        
        # Ajouter l'item à l'inventaire
        inventory_item = InventoryItem.new(
          inventory_id: inventory.id,
          item_id: reward.item.id
        )
        
        if inventory_item.save
          notice += "Vous avez reçu : #{reward.item.name}. "
        end
      end
    end
    
    respond_to do |format|
      format.html { redirect_to character_path(@character), notice: notice }
      format.json { render json: { message: 'Quête terminée', rewards: @quest.quest_rewards }, status: :ok }
    end
  else
    # Avancer à l'étape suivante
    @character_quest.update(current_step: current_step_number + 1)
    
    # Déterminer le message à afficher en fonction du type d'étape suivante
    next_step_message = "Passez à l'étape suivante : #{next_step.description}"
    
    if next_step.step_type == 'battle'
      next_step_message += " (Combat contre #{next_step.pnj&.name || 'un adversaire'})"
    elsif next_step.step_type == 'riddle'
      next_step_message += " (Énigme à résoudre)"
    end
    
    respond_to do |format|
      format.html { 
        redirect_to character_path(@character), 
        notice: "Étape #{current_step_number} complétée. #{next_step_message}" 
      }
      format.json { render json: { message: 'Étape suivante', next_step: next_step }, status: :ok }
    end
  end
end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_quest
      @quest = Quest.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      respond_to do |format|
        format.html { 
          flash[:alert] = "Quête non trouvée."
          redirect_to quests_path
        }
        format.json { render json: { error: "Quête non trouvée" }, status: :not_found }
      end
    end

 

    def quest_params
      # AJOUTEZ CES LIGNES DE DEBUG TEMPORAIRES
      Rails.logger.info "=== QUEST PARAMS DEBUG ==="
      Rails.logger.info "Params originaux: #{params[:quest].inspect}"
      
      # Filtrer les paramètres comme d'habitude
      params_hash = params.require(:quest).permit(
        :title, 
        :description, 
        :level_requirement, 
        :is_repeatable,
        quest_steps_attributes: [:id, :step_number, :description, :step_type, :pnj_id, :riddle_id, :_destroy],
        quest_rewards_attributes: [:id, :item_id, :experience_points, :money_reward, :_destroy]
      )
      
      # DEBUG SUPPLÉMENTAIRE
      Rails.logger.info "Params après permit: #{params_hash.inspect}"
      Rails.logger.info "Quest rewards attributes: #{params_hash[:quest_rewards_attributes].inspect}"
      
      # Filtrer les étapes vides (code existant...)
      if params_hash[:quest_steps_attributes].present?
        params_hash[:quest_steps_attributes].each do |key, step|
          if step[:description].blank?
            if step[:id].present?
              step[:_destroy] = true
            else
              params_hash[:quest_steps_attributes].delete(key)
            end
          end
        end
      end
      
      # Si des quest_rewards_attributes sont présents, filtrer ceux qui sont vides
      if params_hash[:quest_rewards_attributes].present?
        Rails.logger.info "Processing quest rewards..."
        
        params_hash[:quest_rewards_attributes].each do |key, reward|
          has_item = reward[:item_id].present?
          has_exp = reward[:experience_points].present? && reward[:experience_points].to_i > 0
          has_money = reward[:money_reward].present? && reward[:money_reward].to_i > 0
          
          Rails.logger.info "Reward #{key}: item=#{has_item}, exp=#{has_exp}, money=#{has_money}"
          Rails.logger.info "Money value: #{reward[:money_reward].inspect}"
          
          # Supprimer si aucune récompense n'est définie
          unless has_item || has_exp || has_money
            if reward[:id].present?
              reward[:_destroy] = true
            else
              params_hash[:quest_rewards_attributes].delete(key)
            end
          end
        end
      end
      
      Rails.logger.info "Params finaux: #{params_hash.inspect}"
      Rails.logger.info "=========================="
      
      params_hash
    end


    
    # Autoriser uniquement les maîtres du jeu
    def authorize_game_master
      unless current_user.is_game_master?
        respond_to do |format|
          format.html {
            flash[:alert] = "Seuls les maîtres du jeu peuvent gérer les quêtes."
            redirect_to quests_path
          }
          format.json { render json: { error: "Accès refusé" }, status: :forbidden }
        end
      end
    end
end