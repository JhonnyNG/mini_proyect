class Tag < ApplicationRecord
  has_many :article_tags, dependent: :destroy
  has_many :articles, through: :article_tags

  validates :name, presence: true, uniqueness: true

  def self.find_or_create_many(names)
    names.map { |name| find_or_create_by(name: name.strip) }
  end
end
