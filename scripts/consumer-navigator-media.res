let requestAccess: (
  WebAPI.Navigator.t,
  ~keySystem: string,
  ~supportedConfigurations: array<WebAPI.EncryptedMediaExtensionsTypes.mediaKeySystemConfiguration>,
) => promise<WebAPI.MediaKeySystemAccess.t> = WebAPI.Navigator.requestMediaKeySystemAccess

let chainAccess = (navigator: WebAPI.Navigator.t) =>
  requestAccess(
    navigator,
    ~keySystem="unsupported-rescript-webapi-test-key-system",
    ~supportedConfigurations=[],
  )->Promise.then(access => {
    let keySystem: string = access.keySystem
    Promise.resolve(keySystem)
  })
