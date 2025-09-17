class SessionsController < ApplicationController
  before_action :authenticate_user!, only: [:destroy]

  def new
    render body: "Sign in"
  end

  def create
    session[:user_id] = params[:id]
    head :ok
  end

  def destroy
    session[:user_id] = nil
    head :ok
  end
end