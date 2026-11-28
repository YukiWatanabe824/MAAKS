# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Home', type: :request do
  it 'renders the home page without Mapbox settings' do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with('MAPBOX_ACCESS_TOKEN').and_return(nil)
    allow(ENV).to receive(:[]).with('MAPBOX_STYLE').and_return(nil)
    allow(Rails.application.credentials).to receive(:dig).with(:mapbox, :access_token).and_return(nil)
    allow(Rails.application.credentials).to receive(:dig).with(:mapbox, :style).and_return(nil)

    get root_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('地図の設定が未完了です。')
  end
end
