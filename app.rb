# app.rb
require 'sinatra/base'
require 'sinatra/flash'
require_relative 'lib/wordguesser_game'

class WordGuesserApp < Sinatra::Base
  enable :sessions
  register Sinatra::Flash

  # Heroku hostnames must be allowed. You can also just disable this.
  # disable :host_authorization
  set :host_authorization, { permitted_hosts: ['.herokuapp.com', 'localhost', '127.0.0.1'] }

  # Make sure Sinatra can find your views in all environments
  set :views, File.expand_path('views', __dir__)

  before do
    @game = session[:game] || WordGuesserGame.new('')
  end

  after do
    session[:game] = @game
  end

  get '/' do
    redirect '/new'
  end

  get '/new' do
    erb :new
  end

  post '/create' do
    # NOTE: don't change next line - it's needed by autograder!
    word = params[:word] || WordGuesserGame.get_random_word
    # NOTE: don't change previous line - it's needed by autograder!

    @game = WordGuesserGame.new(word)
    redirect '/show'
  end

  # Use WordGuesserGame#guess.
  # If repeat -> flash "You have already used that letter."
  # If invalid -> flash "Invalid guess."
  post '/guess' do
    begin
      accepted = @game.guess(params[:guess].to_s)
      flash[:message] = "You have already used that letter." if accepted == false
    rescue ArgumentError
      flash[:message] = "Invalid guess."
    end
    redirect '/show'
  end

  # After each guess, decide to play/win/lose
  get '/show' do
    case @game.check_win_or_lose
    when :win  then redirect '/win'
    when :lose then redirect '/lose'
    else
      erb :show
    end
  end

  get '/win' do
    erb :win
  end

  get '/lose' do
    erb :lose
  end
end
