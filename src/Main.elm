module Main exposing (main)

import Browser
import Browser.Events
import Html exposing (Html, div)
import Html.Attributes exposing (class)
import Json.Decode as Decode
import List.Extra
import Svg exposing (Svg, circle, svg)
import Svg.Attributes as SvgAttr
import Svg.Events



-- CONSTANTS


canvasWidth : Float
canvasWidth =
    800


canvasHeight : Float
canvasHeight =
    600


canvasHalfWidth : Float
canvasHalfWidth =
    canvasWidth / 2


canvasHalfHeight : Float
canvasHalfHeight =
    canvasHeight / 2


ballRadius : Float
ballRadius =
    30



-- TYPES


type alias Flags =
    {}


type alias Position =
    { x : Float
    , y : Float
    }


type alias BallId =
    Int


type alias Ball =
    { id : BallId
    , position : Position
    }


type alias Model =
    { balls : List Ball
    , draggingBall : Maybe BallId
    , dragOffset : Position
    }


type Msg
    = MouseDown BallId Position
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
    ( { balls =
            [ { id = 1, position = { x = -100, y = -100 } }
            , { id = 2, position = { x = 100, y = -100 } }
            , { id = 3, position = { x = 0, y = 100 } }
            ]
      , draggingBall = Nothing
      , dragOffset = { x = 0, y = 0 }
      }
    , Cmd.none
    )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        MouseDown ballId clickPos ->
            case List.Extra.find (\b -> b.id == ballId) model.balls of
                Just ball ->
                    let
                        offset =
                            { x = clickPos.x - ball.position.x
                            , y = clickPos.y - ball.position.y
                            }
                    in
                    ( { model | draggingBall = Just ballId, dragOffset = offset }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        MouseMove mousePos ->
            case model.draggingBall of
                Just ballId ->
                    let
                        newPosition =
                            { x = mousePos.x - model.dragOffset.x
                            , y = mousePos.y - model.dragOffset.y
                            }

                        updatedBalls =
                            model.balls
                                |> List.map
                                    (\ball ->
                                        if ball.id == ballId then
                                            { ball | position = newPosition }

                                        else
                                            ball
                                    )
                    in
                    ( { model | balls = updatedBalls }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        MouseUp ->
            ( { model | draggingBall = Nothing }, Cmd.none )


subscriptions : Model -> Sub Msg
subscriptions model =
    case model.draggingBall of
        Just _ ->
            Browser.Events.onMouseUp (Decode.succeed MouseUp)

        Nothing ->
            Sub.none


view : Model -> Html Msg
view model =
    div [ class "w-full h-screen flex items-center justify-center" ]
        [ svg
            ([ SvgAttr.width (String.fromFloat canvasWidth)
             , SvgAttr.height (String.fromFloat canvasHeight)
             , SvgAttr.viewBox
                (String.fromFloat -canvasHalfWidth
                    ++ " "
                    ++ String.fromFloat -canvasHalfHeight
                    ++ " "
                    ++ String.fromFloat canvasWidth
                    ++ " "
                    ++ String.fromFloat canvasHeight
                )
             , SvgAttr.class "border border-gray-700 bg-gray-800"
             ]
                ++ (case model.draggingBall of
                        Just _ ->
                            [ Svg.Events.on "mousemove" mouseMoveDecoder ]

                        Nothing ->
                            []
                   )
            )
            (List.map viewBall model.balls)
        ]


viewBall : Ball -> Svg Msg
viewBall ball =
    circle
        [ SvgAttr.cx (String.fromFloat ball.position.x)
        , SvgAttr.cy (String.fromFloat ball.position.y)
        , SvgAttr.r (String.fromFloat ballRadius)
        , SvgAttr.fill "#60a5fa"
        , SvgAttr.stroke "#3b82f6"
        , SvgAttr.strokeWidth "2"
        , SvgAttr.class "cursor-pointer"
        , Svg.Events.on "mousedown" (mouseDownDecoder ball.id)
        ]
        []



-- HELPERS


toSvgCoordinates : Float -> Float -> Position
toSvgCoordinates offsetX offsetY =
    { x = offsetX - canvasHalfWidth
    , y = offsetY - canvasHalfHeight
    }


mouseDownDecoder : BallId -> Decode.Decoder Msg
mouseDownDecoder ballId =
    Decode.map2
        (\offsetX offsetY ->
            MouseDown ballId (toSvgCoordinates offsetX offsetY)
        )
        (Decode.field "offsetX" Decode.float)
        (Decode.field "offsetY" Decode.float)


mouseMoveDecoder : Decode.Decoder Msg
mouseMoveDecoder =
    Decode.map2
        (\offsetX offsetY ->
            MouseMove (toSvgCoordinates offsetX offsetY)
        )
        (Decode.field "offsetX" Decode.float)
        (Decode.field "offsetY" Decode.float)
