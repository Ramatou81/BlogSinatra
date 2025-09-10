require 'sinatra'
require 'json'
require 'securerandom'

FILE = 'articles.json'

# Charger les articles
def load_articles
return [] unless File.exist?(FILE)
JSON.parse(File.read(FILE))
end

# Sauvegarder les articles
def save_articles(articles)
File.write(FILE, JSON.pretty_generate(articles))
end



# Page d'accueil - liste des articles
get '/' do
articles = load_articles
erb :index, locals: { articles: articles }
end

# Formulaire création
get '/new' do
erb :new
end

# Traitement création
post '/create' do
articles = load_articles
new_article = {
    "id" => SecureRandom.uuid,
    "title" => params[:title],
    "content" => params[:content],
    "comments" => [] # Ajout des commentaires dès la création
}
articles << new_article
save_articles(articles)
redirect '/'
end

# Supprimer un article
post '/delete/:id' do 
articles = load_articles
articles.reject! { |article| article["id"] == params[:id] }
save_articles(articles)
redirect '/'
end

# Formulaire modification
get '/edit/:id' do
articles = load_articles
article = articles.find { |a| a["id"] == params[:id] }
halt 404, "Article introuvable" unless article
erb :edit, locals: { article: article }
end

# Traitement modification
post '/update/:id' do
articles = load_articles
article = articles.find { |a| a["id"] == params[:id] }
halt 404, "Article introuvable" unless article

article["title"] = params[:title]
article["content"] = params[:content]
save_articles(articles)
redirect '/'
end

# Détail article + commentaires
get '/article/:id' do
articles = load_articles
article = articles.find { |a| a["id"] == params[:id] }
halt 404, "Article introuvable" unless article
erb :show, locals: { article: article }
end

# Ajouter un commentaire
post '/article/:id/comment' do
articles = load_articles
article = articles.find { |a| a["id"] == params[:id] }
halt 404, "Article introuvable" unless article

comment = {
    "author" => params[:author],
    "body" => params[:body],
    "date" => Time.now.strftime("%Y-%m-%d %H:%M")
}

article["comments"] ||= []
article["comments"] << comment
save_articles(articles)
redirect "/article/#{params[:id]}"
end

#Supprimer un commentaire
post '/article/:article_id/comment/:index/delete' do
    articles = load_articles
    article = articles.find { |a| a["id"] == params[:article_id] }
    halt 404, "Article introuvable" unless article

    index = params[:index].to_i
    article["comments"].delete_at(index)
    save_articles(articles)

    redirect "/article/#{params[:article_id]}"
end


#modification d’un commentaire
get '/article/:article_id/comment/:index/edit' do
    articles = load_articles
    article = articles.find { |a| a["id"] == params[:article_id] }
    halt 404, "Article introuvable" unless article

    index = params[:index].to_i
    comment = article["comments"][index]
    halt 404, "Commentaire introuvable" unless comment

    erb :edit_comment, locals: { article: article, comment: comment, index: index }
end


#Traitement de la modification
post '/article/:article_id/comment/:index/update' do
    articles = load_articles
    article = articles.find { |a| a["id"] == params[:article_id] }
    halt 404, "Article introuvable" unless article

    index = params[:index].to_i
    comment = article["comments"][index]
    halt 404, "Commentaire introuvable" unless comment

    comment["author"] = params[:author]
    comment["body"] = params[:body]
    comment["date"] = Time.now.strftime("%Y-%m-%d %H:%M")

    save_articles(articles)
    redirect "/article/#{params[:article_id]}"
end
