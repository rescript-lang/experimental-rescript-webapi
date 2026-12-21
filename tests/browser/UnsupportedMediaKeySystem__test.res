let request = () =>
  Navigator.requestMediaKeySystemAccess(
    DomGlobal.navigator,
    ~keySystem="rescript-webapi-unsupported-key-system",
    ~supportedConfigurations=[{}],
  )
