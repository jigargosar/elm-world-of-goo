module Main exposing (main)

import Browser
import Browser.Events
import Html exposing (Html, div)
import Html.Attributes exposing (class)
import Json.Decode as Decode
import Svg exposing (Svg, circle, svg)
import Svg.Attributes as SvgAttr
import Svg.Events


type alias Flags =
    {}


type alias Position =
    { x : Float
    , y : Float
    }


type alias Model =
    { ballPosition : Position
    , isDragging : Bool
    , dragOffset : Position
    }


type Msg
    = MouseDown Position
    | MouseMove Position
    | MouseUp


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
      , isDragging = False
      , dragOffset = { x = 0, y = 0 }
      }
    , Cmd.none
    )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        MouseDown clickPos ->
            let
                offset =
                    { x = clickPos.x - model.ballPosition.x
                    , y = clickPos.y - model.ballPosition.y
                    }
            in
            ( { model | isDragging = True, dragOffset = offset }, Cmd.none )

        MouseMove mousePos ->
            if model.isDragging then
                let
                    newPosition =
                        { x = mousePos.x - model.dragOffset.x
                        , y = mousePos.y - model.dragOffset.y
                        }
                in
                ( { model | ballPosition = newPosition }, Cmd.none )

            else
                ( model, Cmd.none )

        MouseUp ->
            ( { model | isDragging = False }, Cmd.none )


subscriptions : Model -> Sub Msg
subscriptions model =
    if model.isDragging then
        Sub.batch
            [ Browser.Events.onMouseMove (svgCoordinateDecoder 800 600)
            , Browser.Events.onMouseUp (Decode.succeed MouseUp)
            ]

    else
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
        , Svg.Events.on "mousedown" (svgCoordinateDecoder 800 600)
        ]
        []


svgCoordinateDecoder : Float -> Float -> Decode.Decoder Msg
svgCoordinateDecoder width height =
    Decode.map3
        (\eventType offsetX offsetY ->
            let
                svgX =
                    offsetX - (width / 2)

                svgY =
                    offsetY - (height / 2)
            in
            if eventType == "mousedown" then
                MouseDown { x = svgX, y = svgY }

            else
                MouseMove { x = svgX, y = svgY }
        )
        (Decode.field "type" Decode.string)
        (Decode.field "offsetX" Decode.float)
        (Decode.field "offsetY" Decode.float)
