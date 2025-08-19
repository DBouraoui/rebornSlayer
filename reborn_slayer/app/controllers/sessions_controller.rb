class SessionsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:create]

  def new
    # Affiche le formulaire de connexion
  end

  def create
    user = User.find_by(email: params[:email])
    
    if user&.authenticate(params[:password])
      # Pour l'authentification basée sur les sessions
      session[:user_id] = user.id
      
      # Générer un token JWT pour l'API
      token = nil
      exp_time = nil
      
      begin
        token = JsonWebToken.encode(user_id: user.id)
        exp_time = Time.now + 24.hours.to_i
      rescue => e
        Rails.logger.error("Erreur JWT: #{e.message}")
        # Continue sans token en cas d'erreur
      end
      
      # Stocker le token dans les cookies pour l'utiliser dans les requêtes API
      if token
        cookies[:jwt_token] = {
          value: token,
          expires: exp_time,
          httponly: true
        }
      end
      
      # Répondre selon le format demandé
      respond_to do |format|
        format.html { 
          redirect_to user_path(user), notice: "Connexion réussie" 
        }
        format.json { 
          render json: { 
            message: "Connexion réussie", 
            user: {
              id: user.id,
              username: user.username,
              email: user.email
            },
            token: token,
            exp: exp_time&.strftime("%m-%d-%Y %H:%M")
          }, status: :ok 
        }
      end
    else
      respond_to do |format|
        format.html { 
          flash.now[:alert] = "Email ou mot de passe invalide"
          render :new, status: :unauthorized 
        }
        format.json { 
          render json: { error: "Email ou mot de passe invalide" }, status: :unauthorized 
        }
      end
    end
  end

  def destroy
    session[:user_id] = nil
    cookies.delete(:jwt_token)
    
    respond_to do |format|
      format.html { redirect_to login_path, notice: "Déconnecté avec succès" }
      format.json { render json: { message: "Déconnecté avec succès" } }
    end
  end
end