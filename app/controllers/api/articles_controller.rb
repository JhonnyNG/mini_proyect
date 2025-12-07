module Api
  class ArticlesController < BaseController
    skip_before_action :set_current_user, only: [:index, :show]
    before_action :authenticate_api_user!, only: [:create, :update, :destroy, :publish, :unpublish]

    def index
      query = params[:q].to_s.strip
      base = Article.where(published: true).includes(:user, :tags)

      if query.present?
        pattern = "%#{query}%"
        @articles = base.where("title ILIKE ? OR content ILIKE ?", pattern, pattern)
                        .order(created_at: :desc)
                        .page(params[:page])
                        .per(10)
      else
        @articles = base.order(created_at: :desc)
                        .page(params[:page])
                        .per(10)
      end

      render json: {
        articles: @articles.map { |a| article_json(a) },
        total_count: @articles.total_count,
        page: params[:page] || 1,
        per_page: 10
      }
    end

    def show
      @article = Article.find(params[:id])
      authorize! :read, @article

      render json: {
        article: article_json(@article),
        comments: @article.comments.map { |c| comment_json(c) }
      }
    end

    def create
      authorize! :create, Article
      @article = current_user.articles.new(article_params)

      if @article.save
        handle_tags(@article)
        render json: {
          message: 'Artículo creado',
          article: article_json(@article)
        }, status: :created
      else
        render_errors(@article)
      end
    end

    def update
      @article = Article.find(params[:id])
      authorize! :update, @article

      if @article.update(article_params)
        handle_tags(@article)
        render json: {
          message: 'Artículo actualizado',
          article: article_json(@article)
        }
      else
        render_errors(@article)
      end
    end

    def destroy
      @article = Article.find(params[:id])
      authorize! :destroy, @article
      @article.destroy

      render json: { message: 'Artículo eliminado' }
    end

    def publish
      @article = Article.find(params[:id])
      authorize! :update, @article
      @article.publish!

      render json: { message: 'Artículo publicado', article: article_json(@article) }
    end

    def unpublish
      @article = Article.find(params[:id])
      authorize! :update, @article
      @article.unpublish!

      render json: { message: 'Artículo archivado', article: article_json(@article) }
    end

    private

    def article_params
      params.require(:article).permit(:title, :content, :published)
    end

    def handle_tags(article)
      tag_names = params.dig(:article, :tag_names)&.split(',')&.map(&:strip)
      if tag_names.present?
        article.tags = Tag.find_or_create_many(tag_names)
      end
    end

    def article_json(article)
      {
        id: article.id,
        title: article.title,
        content: article.content,
        published: article.published,
        created_at: article.created_at,
        updated_at: article.updated_at,
        user: {
          id: article.user.id,
          email: article.user.email
        },
        tags: article.tags.map { |t| { id: t.id, name: t.name } }
      }
    end

    def comment_json(comment)
      {
        id: comment.id,
        content: comment.content,
        user: {
          id: comment.user.id,
          email: comment.user.email
        },
        created_at: comment.created_at
      }
    end
  end
end
