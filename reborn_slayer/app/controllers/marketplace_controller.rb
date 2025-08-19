class MarketplaceController < ApplicationController
  before_action :require_login
  before_action :set_current_character
  before_action :set_marketplace_item, only: [:show, :buy, :cancel]

  def index
    @marketplace_items = MarketplaceItem.for_sale.includes(:item, :seller)

    # Filtres
    if params[:item_type].present?
      @marketplace_items = @marketplace_items.joins(:item).where(items: { item_type: params[:item_type] })
    end

    if params[:max_price].present?
      @marketplace_items = @marketplace_items.where('price <= ?', params[:max_price])
    end

    if params[:sort] == 'price_asc'
      @marketplace_items = @marketplace_items.order(:price)
    elsif params[:sort] == 'price_desc'
      @marketplace_items = @marketplace_items.order(price: :desc)
    else
      @marketplace_items = @marketplace_items.recent
    end

    @item_types = ['head', 'weapon', 'shield']
  end

  def show
    @can_buy = @marketplace_item.can_be_sold_to?(@current_character)
  end

  def my_sales
    @my_marketplace_items = MarketplaceItem.where(seller: @current_character)
                                          .includes(:item, :buyer)
                                          .recent
  end

  def sell
    @item = Item.find(params[:item_id])
    
    # Vérifier que le personnage possède cet objet
    unless @current_character.inventory.inventory_items.where(item: @item).exists?
      flash[:alert] = "Vous ne possédez pas cet objet."
      redirect_to marketplace_index_path
      return
    end

    # Vérifier que l'objet n'est pas équipé
    if item_equipped?(@item)
      flash[:alert] = "Vous ne pouvez pas vendre un objet équipé."
      redirect_to marketplace_index_path
      return
    end

    # Vérifier que l'objet n'est pas déjà en vente
    if @item.marketplace_items.for_sale.exists?
      flash[:alert] = "Cet objet est déjà en vente."
      redirect_to marketplace_index_path
      return
    end

    @marketplace_item = MarketplaceItem.new(item: @item, seller: @current_character)
  end

  def create_sale
    @item = Item.find(params[:item_id])
    @marketplace_item = MarketplaceItem.new(marketplace_item_params)
    @marketplace_item.item = @item
    @marketplace_item.seller = @current_character

    if @marketplace_item.save
      flash[:notice] = "Votre objet a été mis en vente avec succès!"
      redirect_to my_sales_marketplace_index_path
    else
      render :sell
    end
  end

  def buy
    if @marketplace_item.sell_to!(@current_character)
      flash[:notice] = "Achat réussi! L'objet a été ajouté à votre inventaire."
    else
      flash[:alert] = "Impossible d'acheter cet objet. Vérifiez vos fonds ou que l'objet est toujours disponible."
    end
    
    redirect_to marketplace_index_path
  end

  def cancel
    if @marketplace_item.seller == @current_character && @marketplace_item.cancel_sale!
      flash[:notice] = "Vente annulée avec succès."
    else
      flash[:alert] = "Impossible d'annuler cette vente."
    end
    
    redirect_to my_sales_marketplace_index_path
  end

  private

  def set_current_character
    # Permettre de choisir le personnage ou utiliser le premier
    if params[:character_id].present?
      @current_character = current_user.characters.find(params[:character_id])
    else
      @current_character = current_user.characters.first
    end
    
    unless @current_character
      flash[:alert] = "Vous devez avoir un personnage pour accéder au marketplace."
      redirect_to characters_path
    end
  end

  def set_marketplace_item
    @marketplace_item = MarketplaceItem.find(params[:id])
  end

  def marketplace_item_params
    params.require(:marketplace_item).permit(:price, :description)
  end

  def item_equipped?(item)
    inventory = @current_character.inventory
    inventory.head_item == item || inventory.weapon_item == item || inventory.shield_item == item
  end
end