module Main exposing (main)

import Browser
import Browser.Events
import Html exposing (Attribute, Html, div)
import Html.Attributes exposing (class)
import Html.Events
import Json.Decode as Decode exposing (Decoder)
import List.Extra
import Svg exposing (Attribute, Svg, circle, svg)
import Svg.Attributes as SvgAttr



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


canvasViewBox : String
canvasViewBox =
    [ -canvasHalfWidth, -canvasHalfHeight, canvasWidth, canvasHeight ]
        |> List.map String.fromFloat
        |> String.join " "



-- TYPES


type alias Flags =
    {}


type alias Position =
    { x : Float
    , y : Float
    }


type alias RawOffset =
    { offsetX : Float
    , offsetY : Float
    }


type alias BallId =
    Int


type alias Ball =
    { id : BallId
    , position : Position
    }


setBallPosition : Position -> Ball -> Ball
setBallPosition position ball =
    { ball | position = position }


type alias Model =
    { balls : List Ball
    , draggingBall : Maybe BallId
    , dragOffset : Position
    }


updateBallById : BallId -> (Ball -> Ball) -> List Ball -> List Ball
updateBallById id fn balls =
    List.Extra.updateIf (\ball -> ball.id == id) fn balls


type Msg
    = MouseDown BallId RawOffset
    | MouseMove RawOffset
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
        MouseDown ballId rawOffset ->
            case List.Extra.find (\b -> b.id == ballId) model.balls of
                Just ball ->
                    let
                        clickPos =
                            toSvgCoordinates rawOffset

                        offset =
                            { x = clickPos.x - ball.position.x
                            , y = clickPos.y - ball.position.y
                            }
                    in
                    ( { model | draggingBall = Just ballId, dragOffset = offset }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        MouseMove rawOffset ->
            case model.draggingBall of
                Just ballId ->
                    let
                        mousePos =
                            toSvgCoordinates rawOffset

                        newPosition =
                            { x = mousePos.x - model.dragOffset.x
                            , y = mousePos.y - model.dragOffset.y
                            }

                        updatedBalls =
                            updateBallById ballId (setBallPosition newPosition) model.balls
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
             , SvgAttr.viewBox canvasViewBox
             , SvgAttr.class "border border-gray-700 bg-gray-800"
             ]
                ++ (case model.draggingBall of
                        Just _ ->
                            [ onMouseMove (Decode.map MouseMove offsetDecoder) ]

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
        , onMouseDown (Decode.map (MouseDown ball.id) offsetDecoder)
        ]
        []


toSvgCoordinates : RawOffset -> Position
toSvgCoordinates offset =
    { x = offset.offsetX - canvasHalfWidth
    , y = offset.offsetY - canvasHalfHeight
    }


offsetDecoder : Decoder RawOffset
offsetDecoder =
    Decode.map2 RawOffset
        (Decode.field "offsetX" Decode.float)
        (Decode.field "offsetY" Decode.float)


onMouseDown : Decoder msg -> Attribute msg
onMouseDown decoder =
    Html.Events.on "mousedown" decoder


onMouseMove : Decoder msg -> Attribute msg
onMouseMove decoder =
    Html.Events.on "mousemove" decoder
