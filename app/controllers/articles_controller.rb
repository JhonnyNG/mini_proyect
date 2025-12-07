# app/controllers/articles_controller.rb
class ArticlesController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_article, only: [:show, :edit, :update, :destroy, :publish, :unpublish]
  load_and_authorize_resource

  # GET /articles
  def index
    query = params[:q].to_s.strip
    base = Article.where(published: true).includes(:user, :tags)

    if query.present?
      pattern = "%#{query}%"
      @articles = base.where("title ILIKE ? OR content ILIKE ?", pattern, pattern)
                       .order(created_at: :desc)
                       .page(params[:page])
                       .per(5)
    else
      @articles = base.order(created_at: :desc)
                       .page(params[:page])
                       .per(5)
    end
  end

  # GET /articles/drafts
  def drafts
    @articles = current_user.articles.where(published: false)
                                     .order(updated_at: :desc)
                                     .page(params[:page])
                                     .per(5)
  end

  # GET /articles/:id
  def show
    unless @article.published? || @article.user == current_user
      redirect_to root_path, alert: "No puedes ver este artículo."
      return
    end

    # Inicializar comentarios
    @comments = @article.comments.includes(:user).order(created_at: :asc)
    @comment = Comment.new
  end

  # GET /articles/new
  def new
    @article = current_user.articles.new
  end

  # POST /articles
  def create
    is_published = params[:commit] == 'Publicar Artículo'
    @article = current_user.articles.new(article_params.merge(published: is_published))

    if @article.save
      notice_message = is_published ? 'Artículo publicado con éxito.' : 'Borrador guardado.'
      redirect_to is_published ? @article : drafts_articles_path, notice: notice_message
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /articles/:id/edit
  def edit
  end

  # PATCH /articles/:id
  def update
    is_published = params[:commit] == 'Publicar Artículo'
    if @article.update(article_params.merge(published: is_published))
      notice_message = is_published ? 'Artículo publicado con éxito.' : 'Borrador actualizado.'
      redirect_to is_published ? @article : drafts_articles_path, notice: notice_message
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # PATCH /articles/:id/publish
  def publish
    @article.update(published: true)
    redirect_to @article, notice: "Artículo publicado con éxito."
  end

  # PATCH /articles/:id/unpublish
  def unpublish
    @article.update(published: false)
    redirect_to drafts_articles_path, notice: "Artículo movido a borradores."
  end

  # DELETE /articles/:id
  def destroy
    @article.destroy
    redirect_to drafts_articles_path, notice: "Artículo eliminado."
  end

  private

  def set_article
    @article = Article.find(params[:id])
  end

  def article_params
    params.require(:article).permit(:title, :content, :published, :image)
  end
end
