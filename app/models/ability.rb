# app/models/ability.rb

class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new # Usuario invitado (no logueado)

    # Habilidades para TODOS (incluyendo invitados)
    can :read, Article        # Solo artículos publicados por defecto
    can :read, Comment 

    return unless user.persisted? # Solo para usuarios logueados

    if user.admin?
      can :manage, :all
      can :read, :dashboard 
      
    elsif user.moderator?
      can :manage, Article 
      can :manage, Comment
      can :manage, User, id: user.id 
      can :read, :dashboard
      
    elsif user.user?
      can :create, Article 
      can :read, Article                   # Artículos publicados
      can :read, Article, user_id: user.id # Sus propios artículos (borradores)
      
      # Permitir ver la acción personalizada drafts
      can :drafts, Article, user_id: user.id
      
      # Solo sus propios artículos
      can :update, Article, user_id: user.id
      can :destroy, Article, user_id: user.id
      
      # Comentarios
      can :create, Comment
      can :destroy, Comment, user_id: user.id
      
      # Su propia cuenta
      can :manage, User, id: user.id
    end
  end
end
