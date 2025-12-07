module Api
  class CommentsController < BaseController
    def create
      @article = Article.find(params[:article_id])
      @comment = @article.comments.new(comment_params)
      @comment.user = current_user

      if @comment.save
        render json: {
          message: 'Comentario creado',
          comment: comment_json(@comment)
        }, status: :created
      else
        render_errors(@comment)
      end
    end

    def destroy
      @comment = Comment.find(params[:id])
      authorize! :destroy, @comment
      @article = @comment.article

      @comment.destroy
      render json: { message: 'Comentario eliminado' }
    end

    private

    def comment_params
      params.require(:comment).permit(:content)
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
