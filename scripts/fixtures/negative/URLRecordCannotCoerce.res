type shape = {...WebAPI.URL.t}
let fabricate = (record: shape) => (record :> WebAPI.URL.t)
