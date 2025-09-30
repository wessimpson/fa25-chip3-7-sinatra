# app.rb
require 'sinatra/base'
require 'sinatra/flash'
require_relative 'lib/wordguesser_game'

class WordGuesserApp < Sinatra::Base
  enable :sessions
  register Sinatra::Flash

  # Sinatra doesn’t use Rails’ HostAuthorization; you can remove any such setting.

  # Ensure views path works in Heroku and locally
  set :views, File.expand_path('views', __dir__)

  configure do
    $stdout.sync = true
    puts "[boot] WordGuesserApp loaded (env=#{ENV['RACK_ENV'] || 'development'})"
  end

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
    word = params[:word] || WordGuesserGame.get_random_word
    @game = WordGuesserGame.new(word)
    redirect '/show'
  end

  post '/guess' do
    begin
      accepted = @game.guess(params[:guess].to_s)
      flash[:message] = "You have already used that letter." if accepted == false
    rescue ArgumentError
      flash[:message] = "Invalid guess."
    end
    redirect '/show'
  end

  get '/show' do
    case @game.check_win_or_lose
    when :win  then redirect '/win'
    when :lose then redirect '/lose'
    else
      erb :show
    end
  end

  get '/win'  { erb :win }
  get '/lose' { erb :lose }

  # --- TEMP DEBUG HELPERS (optional) ---
  get '/healthz' do
    content_type 'text/plain'
    "OK WordGuesserApp"
  end

  get '/routes' do
    content_type 'text/plain'
    self.class.routes.map { |verb, arr|
      arr.map { |r| "#{verb} #{r[0].inspect}" }
    }.flatten.join("\n")
  end
end
