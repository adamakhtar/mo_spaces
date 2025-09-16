class SessionsController < ApplicationController
  def create
    session[:user_id] = params[:id]
    head :ok
  end

  def destroy
    session[:user_id] = nil
    head :ok
  end
end