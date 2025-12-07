class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :find_article
  load_and_authorize_resource

  def create
    @comment = @article.comments.new(comment_params)
    @comment.user = current_user

    if @comment.save
      redirect_to @article, notice: 'Comentario creado exitosamente.'
    else
      redirect_to @article, alert: 'Error al crear comentario.'
    end
  end

  def destroy
    @comment = Comment.find(params[:id])
    authorize_user!
    @article = @comment.article
    @comment.destroy
    redirect_to @article, notice: 'Comentario eliminado.'
  end

  private

  def find_article
    @article = Article.find(params[:article_id])
  end

  def comment_params
    params.require(:comment).permit(:content)
  end

  def authorize_user!
    redirect_to root_path, alert: 'No autorizado' unless @comment.user_id == current_user.id || current_user.admin?
  end
end
