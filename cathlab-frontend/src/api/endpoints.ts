import api from './client'

export const authApi = {
  login: (username: string, password: string) =>
    api.post('/auth/login', { username, password }),

  switchHospital: (hospitalId: string) =>
    api.post('/auth/switch-hospital', { hospital_id: hospitalId }),
}

export const patientsApi = {
  list: (params?: { search?: string; page?: number }) =>
    api.get('/patients', { params }),

  get: (id: string) =>
    api.get(`/patients/${id}`),

  create: (data: Record<string, unknown>) =>
    api.post('/patients', { patient: data }),
}

export const videosApi = {
  list: (params?: { page?: number }) =>
    api.get('/videos', { params }),

  get: (id: string) =>
    api.get(`/videos/${id}`),

  initiateUpload: (data: {
    patient_id: string
    file_name: string
    file_size: number
    content_type?: string
  }) => api.post('/videos/initiate-upload', data),

  completeUpload: (videoId: string, uploadId: string, parts: { part_number: number; etag: string }[]) =>
    api.post(`/videos/${videoId}/complete`, { upload_id: uploadId, parts }),

  requestMp4: (videoId: string) =>
    api.get(`/videos/${videoId}/download-mp4`),
}

export const publicApi = {
  requestAccess: (code: string) =>
    api.post(`/public/videos/${code}/request-access`),

  verifyOtp: (code: string, otp: string) =>
    api.post(`/public/videos/${code}/verify`, { otp }),

  downloadDicom: (videoId: string, sessionToken: string) =>
    api.get(`/public/videos/${videoId}/download-dicom`, { params: { session_token: sessionToken } }),

  downloadMp4: (videoId: string, sessionToken: string) =>
    api.get(`/public/videos/${videoId}/download-mp4`, { params: { session_token: sessionToken } }),
}
