/**
Use `make` or `parse` rather than a record literal or spread. To copy a URL,
pass its `href` to `make`. Direct writes such as `url.hash = "#details"` update
the native URL and produce warning 111 on ReScript 13.0.0-alpha.7.
*/
@editor.completeFrom(URL)
type t = UrlTypes.url = private {...UrlTypes.url}

/**
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/URL)
*/
@throws(JsExn) @new
external make: (~url: string, ~base: string=?) => UrlTypes.url = "URL"

/**
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/URL/parse_static)
*/
@scope("URL")
external parse: (~url: string, ~base: string=?) => Null.t<UrlTypes.url> = "parse"

/**
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/URL/canParse_static)
*/
@scope("URL")
external canParse: (~url: string, ~base: string=?) => bool = "canParse"

/**
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/URL/toJSON)
*/
@send
external toJSON: UrlTypes.url => string = "toJSON"

/**
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/URL/createObjectURL_static)
*/
@scope("URL")
external createObjectURL: unknown => string = "createObjectURL"

/**
[Read more on MDN](https://developer.mozilla.org/docs/Web/API/URL/revokeObjectURL_static)
*/
@scope("URL")
external revokeObjectURL: string => unit = "revokeObjectURL"

module URLSearchParams = URLSearchParams
module Types = UrlTypes
