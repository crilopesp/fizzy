class Cards::DuplicationsController < ApplicationController
  include CardScoped

  def create
    redirect_to @card.duplicate
  end
end