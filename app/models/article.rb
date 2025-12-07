class Article < ApplicationRecord
  belongs_to :user
  has_many :comments, dependent: :destroy
  has_many :article_tags, dependent: :destroy
  has_many :tags, through: :article_tags
  has_one_attached :image

  # CORRECCIÓN DE VALIDACIONES: 
  # Solo se requiere título y contenido si el artículo está marcado como publicado.
  validates :title, presence: true, length: { minimum: 5 }, if: :published?
  validates :content, presence: true, if: :published?

  # Scopes:
  scope :published, -> { where(published: true) }
  scope :unpublished, -> { where(published: false) } # Añadido para la vista de borradores
  scope :recent, -> { order(created_at: :desc) }

  # Métodos de publicación (Aunque en el controlador usamos update directamente, los mantenemos para claridad)
  def publish!
    update(published: true)
  end

  def unpublish!
    update(published: false)
  end
end