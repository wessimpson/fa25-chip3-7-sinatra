# lib/wordguesser_game.rb
require 'net/http'
require 'uri'

class WordGuesserGame
  attr_accessor :word, :guesses, :wrong_guesses

  def initialize(new_word)
    @word          = (new_word || '').downcase
    @guesses       = ''   # correct letters
    @wrong_guesses = ''   # incorrect letters
  end

  def guess(letter)
    raise ArgumentError if letter.nil? || letter.empty?

    ch = letter.downcase[0]
    raise ArgumentError unless ch =~ /[a-z]/  # must be alphabetic

    return false if @guesses.include?(ch) || @wrong_guesses.include?(ch)

    if @word.include?(ch)
      @guesses << ch
    else
      @wrong_guesses << ch
    end
    true
  end

  def word_with_guesses
    @word.chars.map { |c| @guesses.include?(c) ? c : '-' }.join
  end

  def check_win_or_lose
    return :win  if word_with_guesses == @word
    return :lose if @wrong_guesses.length >= 7
    :play
  end

  def self.get_random_word
    uri = URI.parse('http://randomword.saasbook.info/RandomWord')
    Net::HTTP.start(uri.host, uri.port) do |http|
      req = Net::HTTP::Post.new(uri.request_uri)
      res = http.request(req)
      (res.body || '').strip
    end
  end
end
