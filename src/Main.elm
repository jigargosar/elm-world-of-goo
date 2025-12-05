module Main exposing (main)

import Browser
import Html exposing (Html, div)
import Html.Attributes exposing (class)
import Svg exposing (Svg, circle, svg)
import Svg.Attributes as SvgAttr


type alias Flags =
    {}


type alias Position =
    { x : Float
    , y : Float
    }


type alias Model =
    { ballPosition : Position
    }


type Msg
    = NoOp


main : Program Flags Model Msg
main =
    Browser.element
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        }


init : Flags -> ( Model, Cmd Msg )
init _ =
    ( { ballPosition = { x = 0, y = 0 }
      }
    , Cmd.none
    )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        NoOp ->
            ( model, Cmd.none )


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.none


view : Model -> Html Msg
view model =
    div [ class "w-full h-screen flex items-center justify-center" ]
        [ svg
            [ SvgAttr.width "800"
            , SvgAttr.height "600"
            , SvgAttr.viewBox "-400 -300 800 600"
            , SvgAttr.class "border border-gray-700 bg-gray-800"
            ]
            [ viewBall model.ballPosition
            ]
        ]


viewBall : Position -> Svg Msg
viewBall pos =
    circle
        [ SvgAttr.cx (String.fromFloat pos.x)
        , SvgAttr.cy (String.fromFloat pos.y)
        , SvgAttr.r "30"
        , SvgAttr.fill "#60a5fa"
        , SvgAttr.stroke "#3b82f6"
        , SvgAttr.strokeWidth "2"
        , SvgAttr.class "cursor-pointer"
        ]
        []
