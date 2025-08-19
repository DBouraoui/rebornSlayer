class BattlesController < ApplicationController
  # before_action :authenticate_jwt_request, if: -> { request.format.json? }
  before_action :require_login, unless: -> { request.format.json? }
  before_action :set_battle, only: [:show, :update, :perform_action, :auto_battle]
  before_action :authorize_character_owner, only: [:show, :update, :perform_action, :auto_battle]
  # SUPPRIMEZ cette ligne qui cause le problème :
  # before_action :ensure_json_params

  # GET /battles/1
  def show
    @character = @battle.character
    @pnj = @battle.pnj
    
    # Charger le log de combat pour l'afficher
    @battle_log = @battle.formatted_battle_log
    
    # Vérifier si ce combat est lié à une étape de quête
    @quest_step = QuestStep.find_by(pnj_id: @pnj.id, step_type: 'battle')
    @quest = @quest_step&.quest
    @character_quest = CharacterQuest.find_by(character: @character, quest: @quest) if @quest
    
    # Stats du personnage pour la vue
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
    
    respond_to do |format|
      format.html
      format.json { 
        render json: @battle.to_json(
          include: [:character, :pnj], 
          methods: [:formatted_battle_log]
        ) 
      }
    end
  end

  # POST /battles
  def create
    @character = Character.find(params[:character_id])
    @pnj = Pnj.find(params[:pnj_id])
    
    unless @character.user == current_user
      respond_to do |format|
        format.html { 
          flash[:alert] = "Vous n'êtes pas autorisé à effectuer cette action."
          redirect_to characters_path
        }
        format.json { render json: { error: "Non autorisé" }, status: :forbidden }
      end
      return
    end
    
    # Vérifier si un combat est déjà en cours
    existing_battle = Battle.find_by(character: @character, pnj: @pnj, is_finished: false)
    
    if existing_battle
      respond_to do |format|
        format.html { redirect_to battle_path(existing_battle) }
        format.json { render json: existing_battle, status: :ok }
      end
      return
    end
    
    # Créer un nouveau combat
    @battle = Battle.new(
      character: @character,
      pnj: @pnj,
      mode: params[:mode] || 'mode_manual'
    )
    
    if @battle.save
      if @battle.mode_automatic?
        @battle.auto_battle
        
        if @battle.character_won
          handle_quest_progress(@battle)
          give_experience_reward(@battle)
        end
      end
      
      respond_to do |format|
        format.html { redirect_to battle_path(@battle), notice: 'Combat initié!' }
        format.json { render json: @battle, status: :created }
      end
    else
      respond_to do |format|
        format.html { 
          flash[:alert] = "Erreur lors de la création du combat: #{@battle.errors.full_messages.join(', ')}"
          redirect_to character_path(@character)
        }
        format.json { render json: { errors: @battle.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /battles/1
  def update
    if @battle.update(battle_params)
      if @battle.mode_automatic? && !@battle.is_finished?
        @battle.auto_battle
        
        if @battle.is_finished?
          if @battle.character_won
            handle_quest_progress(@battle)
            give_experience_reward(@battle)
          end
        end
      end
      
      respond_to do |format|
        format.html { redirect_to battle_path(@battle), notice: 'Combat mis à jour.' }
        format.json { render json: @battle, status: :ok }
      end
    else
      respond_to do |format|
        format.html { render :show }
        format.json { render json: { errors: @battle.errors.full_messages }, status: :unprocessable_entity }
      end
    end
  end

  # POST /battles/:id/perform_action
  def perform_action
    puts "=== DEBUG PERFORM ACTION ==="
    puts "Request format: #{request.format}"
    puts "Params: #{params.inspect}"
    puts "Content-Type: #{request.content_type}"
    
    if @battle.is_finished?
      render json: { 
        success: false, 
        error: "Ce combat est déjà terminé." 
      }, status: :unprocessable_entity
      return
    end
    
    # Rails parse automatiquement le JSON dans params si Content-Type est correct
    action_type = params[:action_type]
    puts "Action type reçu: #{action_type.inspect}"
    
    unless ['attack', 'special_attack', 'defend'].include?(action_type)
      render json: { 
        success: false, 
        error: "Action non valide: #{action_type}" 
      }, status: :unprocessable_entity
      return
    end
    
    # Sauvegarder l'état avant l'action
    character_hp_before = @battle.character_remaining_health
    pnj_hp_before = @battle.pnj_remaining_health
    
    # Exécuter le tour de combat
    success = @battle.execute_turn(action_type)
    
    if success
      # Calculer les dégâts
      character_damage = character_hp_before - @battle.character_remaining_health
      pnj_damage = pnj_hp_before - @battle.pnj_remaining_health
      
      # Message de notification
      notification_message = case action_type
      when 'attack'
        pnj_damage > 0 ? "#{@battle.character.name} attaque pour #{pnj_damage} dégâts !" : "#{@battle.character.name} rate son attaque !"
      when 'special_attack'
        pnj_damage > 0 ? "#{@battle.character.name} utilise son attaque spéciale ! #{pnj_damage} dégâts !" : "L'attaque spéciale échoue !"
      when 'defend'
        "#{@battle.character.name} se défend et réduit les dégâts !"
      else
        "Action inconnue"
      end
      
      # Type de notification
      notification_type = case action_type
      when 'special_attack' then 'special'
      when 'attack' then 'attack'
      when 'defend' then 'defend'
      else 'info'
      end
      
      puts "Message: #{notification_message}"
      puts "Type: #{notification_type}"
      
      # Réponse JSON
      response_data = {
        success: true,
        message: notification_message,
        type: notification_type,
        character_hp: @battle.character_remaining_health,
        character_max_hp: @battle.character.total_health,
        pnj_hp: @battle.pnj_remaining_health,
        pnj_max_hp: @battle.pnj.health,
        turn_count: @battle.turn_count,
        battle_finished: @battle.is_finished?,
        character_won: @battle.character_won,
        character_special_cooldown: @battle.character_special_attack_cooldown,
        pnj_special_cooldown: @battle.pnj_special_attack_cooldown
      }
      
      # Si combat terminé
      if @battle.is_finished?
        if @battle.character_won
          handle_quest_progress(@battle)
          give_experience_reward(@battle)
          response_data[:type] = 'victory'
          response_data[:message] = "🎉 VICTOIRE ! #{notification_message}"
        else
          response_data[:type] = 'defeat'
          response_data[:message] = "💀 DÉFAITE... #{notification_message}"
        end
      end
      
      puts "Réponse finale: #{response_data.inspect}"
      
      # Réponse JSON avec headers explicites
      response.headers['Content-Type'] = 'application/json'
      render json: response_data, status: :ok
    else
      response.headers['Content-Type'] = 'application/json'
      render json: { 
        success: false, 
        error: "Action impossible à réaliser." 
      }, status: :unprocessable_entity
    end
  rescue => e
    puts "Erreur dans perform_action: #{e.message}"
    puts e.backtrace.first(10)
    response.headers['Content-Type'] = 'application/json'
    render json: { 
      success: false, 
      error: "Erreur serveur: #{e.message}" 
    }, status: :internal_server_error
  end

  # POST /battles/:id/auto_battle
  def auto_battle
    if @battle.is_finished?
      respond_to do |format|
        format.html { 
          flash[:alert] = "Ce combat est déjà terminé."
          redirect_to battle_path(@battle)
        }
        format.json { render json: { error: "Combat terminé" }, status: :unprocessable_entity }
      end
      return
    end
    
    @battle.update(mode: 'mode_automatic')
    success = @battle.auto_battle
    
    if success && @battle.is_finished? && @battle.character_won
      handle_quest_progress(@battle)
      give_experience_reward(@battle)
    end
    
    respond_to do |format|
      format.html { 
        if @battle.character_won
          flash[:notice] = "Victoire automatique ! Vous avez triomphé en #{@battle.turn_count} tours !"
        else
          flash[:alert] = "Défaite automatique... Vous avez été vaincu en #{@battle.turn_count} tours."
        end
        redirect_to battle_path(@battle)
      }
      format.json { render json: @battle, status: :ok }
    end
  end

  private
    
    def set_battle
      @battle = Battle.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      respond_to do |format|
        format.html { 
          flash[:alert] = "Combat non trouvé."
          redirect_to characters_path
        }
        format.json { render json: { error: "Combat non trouvé" }, status: :not_found }
      end
    end
    
    def battle_params
      params.require(:battle).permit(:mode)
    end
    
    def authorize_character_owner
      unless @battle.character.user == current_user
        respond_to do |format|
          format.html { 
            flash[:alert] = "Vous n'êtes pas autorisé à accéder à ce combat."
            redirect_to characters_path
          }
          format.json { render json: { error: "Non autorisé" }, status: :forbidden }
        end
      end
    end
    
    def handle_quest_progress(battle)
      quest_steps = QuestStep.where(pnj_id: battle.pnj_id, step_type: 'battle')
      
      quest_steps.each do |step|
        character_quest = CharacterQuest.find_by(
          character_id: battle.character_id,
          quest_id: step.quest_id,
          status: 'in_progress',
          current_step: step.step_number
        )
        
        if character_quest
          character_quest.update(battle_completed: true)
        end
      end
    end
    
    def give_experience_reward(battle)
      character = battle.character
      old_level = character.level
      
      exp_gained = battle.send(:calculate_experience_reward)
      
      character.experience += exp_gained
      character.save
      
      if defined?(LevelService) && LevelService.respond_to?(:check_level_up)
        if LevelService.check_level_up(character)
          character.reload
          battle.add_to_log("🎉 #{character.name} monte au niveau #{character.level}!")
          character.send(:update_special_abilities)
        end
      end
      
      battle.save
    end
end