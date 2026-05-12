Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # Authentication
      post 'auth/login', to: 'auth#login'
      post 'auth/switch-hospital', to: 'auth#switch_hospital'

      # Patients
      resources :patients, only: [:index, :show]

      # Videos - Authenticated
      get 'videos', to: 'videos#index'
      get 'videos/:id', to: 'videos#show'
      post 'videos/initiate-upload', to: 'videos#initiate_upload'
      post 'videos/:id/complete', to: 'videos#complete'
      get 'videos/:id/download-dicom', to: 'videos#download_dicom'
      get 'videos/:id/download-mp4', to: 'videos#download_mp4'
      get 'videos/:id/stream', to: 'videos#stream'

      # Public Video Access (no authentication required)
      namespace :public do
        post 'videos/:id/request-access', to: 'video_access#request_access'
        post 'videos/:id/verify', to: 'video_access#verify'
        get 'videos/:id/download-dicom', to: 'video_access#download_dicom'
        get 'videos/:id/download-mp4', to: 'video_access#download_mp4'
        get 'videos/:id/stream', to: 'video_access#stream'
      end
    end
  end

  # Health check endpoint
  get 'health', to: proc { [200, {}, ['OK']] }
end
