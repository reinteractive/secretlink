class AuthTokensController < ApplicationController
  before_action :check_recaptcha, only: :create

  def show
    auth_token = AuthToken.find_by(hashed_token: params[:id])
    if auth_token.present?
      validate_email!(auth_token.email)
      auth_token.delete
      redirect_to new_secret_path
    else
      flash[:message] = "Sorry, we don't know who you are, try sending a new token!"
      render :new
    end
  end

  def new
    if validated_email?
      flash.now[:message] = helpers.safe_join([
        "You have already verified your email as #{validated_email}.",
        helpers.tag.br,
        "If you want, you can just go ahead and ",
        helpers.link_to("create another secret", new_secret_path),
        " with this address."
      ])
    end
  end

  def create
    auth_token = AuthTokenService.generate(auth_token_params)
    if auth_token.valid?
      flash.now[:message] = "A token has been generated and sent to #{auth_token_params['email']}"
    else
      flash.now[:message] = error_messages_html(auth_token)
    end
    render :new
  end

  private

  def auth_token_params
    params.require(:auth_token).permit(:email)
  end

  def check_recaptcha
    unless verify_recaptcha
      flash[:error] = flash[:recaptcha_error]
      render :new
    end
  end
end
