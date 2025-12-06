module Main exposing (main)

import Browser
import Browser.Events
import Dict exposing (Dict)
import Html exposing (Html)
import Html.Events.Extra.Pointer as Pointer
import Svg exposing (Svg)
import Svg.Attributes as SA
import Time exposing (Posix)



-- Constants


ballRadius : Float
ballRadius =
    15.0


dampingFactor : Float
dampingFactor =
    0.99


type alias BallId =
    Int


type alias Position =
    { x : Float
    , y : Float
    }


type alias Vector =
    { x : Float
    , y : Float
    }


type alias Ball =
    { id : BallId
    , position : Position
    , velocity : Vector
    , mass : Float
    }


type alias Strand =
    { ball1 : BallId
    , ball2 : BallId
    }


type DragState
    = NotDragging
    | Dragging DragInfo


type alias DragInfo =
    { ballId : BallId
    , offset : Vector
    }


type alias Model =
    { balls : Dict BallId Ball
    , strands : List Strand
    , nextBallId : BallId
    , svgWidth : Float
    , svgHeight : Float
    , gravity : Float
    , dragState : DragState
    }


type Msg
    = Tick Float
    | PointerDown BallId Float Float
    | PointerMove Float Float
    | PointerUp


init : () -> ( Model, Cmd Msg )
init _ =
    let
        initialBalls =
            [ { id = 1
              , position = { x = 200, y = 500 }
              , velocity = { x = 0, y = 0 }
              , mass = 1.0
              }
            , { id = 2
              , position = { x = 300, y = 480 }
              , velocity = { x = 0, y = 0 }
              , mass = 1.0
              }
            , { id = 3
              , position = { x = 400, y = 520 }
              , velocity = { x = 0, y = 0 }
              , mass = 1.0
              }
            , { id = 4
              , position = { x = 350, y = 100 }
              , velocity = { x = 0, y = 0 }
              , mass = 1.0
              }
            ]
                |> List.map (\b -> ( b.id, b ))
                |> Dict.fromList
    in
    ( { balls = initialBalls
      , strands =
            [ { ball1 = 1, ball2 = 2 }
            , { ball1 = 2, ball2 = 3 }
            , { ball1 = 1, ball2 = 3 }
            ]
      , nextBallId = 5
      , svgWidth = 800
      , svgHeight = 600
      , gravity = 200.0
      , dragState = NotDragging
      }
    , Cmd.none
    )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        Tick dt ->
            ( onTick dt model, Cmd.none )

        PointerDown ballId x y ->
            case Dict.get ballId model.balls of
                Nothing ->
                    ( model, Cmd.none )

                Just ball ->
                    let
                        offset =
                            { x = ball.position.x - x
                            , y = ball.position.y - y
                            }
                    in
                    ( { model | dragState = Dragging { ballId = ballId, offset = offset } }
                    , Cmd.none
                    )

        PointerMove x y ->
            case model.dragState of
                NotDragging ->
                    ( model, Cmd.none )

                Dragging info ->
                    let
                        newPosition =
                            { x = x + info.offset.x
                            , y = y + info.offset.y
                            }

                        updatedBalls =
                            Dict.update info.ballId
                                (Maybe.map
                                    (\ball ->
                                        { ball
                                            | position = newPosition
                                            , velocity = { x = 0, y = 0 }
                                        }
                                    )
                                )
                                model.balls
                    in
                    ( { model | balls = updatedBalls }, Cmd.none )

        PointerUp ->
            ( { model | dragState = NotDragging }, Cmd.none )


onTick : Float -> Model -> Model
onTick dt model =
    let
        draggedBallId =
            getDraggedBallId model.dragState

        updatedBalls =
            model.balls
                |> Dict.map
                    (\id ball ->
                        if Just id == draggedBallId then
                            ball

                        else
                            updateBallPhysics dt model.gravity model.svgHeight ball
                    )
    in
    { model | balls = updatedBalls }


getDraggedBallId : DragState -> Maybe BallId
getDraggedBallId dragState =
    case dragState of
        NotDragging ->
            Nothing

        Dragging info ->
            Just info.ballId


updateBallPhysics : Float -> Float -> Float -> Ball -> Ball
updateBallPhysics dt gravity groundLevel ball =
    let
        gravityForce =
            ball.mass * gravity

        acceleration =
            gravityForce / ball.mass

        newVelocity =
            ball.velocity.y + acceleration * dt

        dampedVelocity =
            newVelocity * dampingFactor

        newY =
            ball.position.y + dampedVelocity * dt

        maxY =
            groundLevel - ballRadius

        finalY =
            min newY maxY

        finalVelocity =
            if finalY >= maxY then
                0

            else
                dampedVelocity
    in
    { ball
        | position = { x = ball.position.x, y = finalY }
        , velocity = { x = ball.velocity.x, y = finalVelocity }
    }


view : Model -> Html Msg
view model =
    Svg.svg
        [ SA.viewBox ("0 0 " ++ String.fromFloat model.svgWidth ++ " " ++ String.fromFloat model.svgHeight)
        , SA.width (String.fromFloat model.svgWidth)
        , SA.height (String.fromFloat model.svgHeight)
        , Pointer.onMove
            (\event ->
                let
                    ( x, y ) =
                        event.pointer.offsetPos
                in
                PointerMove x y
            )
        , Pointer.onUp (\_ -> PointerUp)
        ]
        [ Svg.g [] (List.map (renderStrand model.balls) model.strands)
        , Svg.g [] (model.balls |> Dict.values |> List.map renderBall)
        ]


renderStrand : Dict BallId Ball -> Strand -> Svg Msg
renderStrand balls strand =
    case ( Dict.get strand.ball1 balls, Dict.get strand.ball2 balls ) of
        ( Just b1, Just b2 ) ->
            Svg.line
                [ SA.x1 (String.fromFloat b1.position.x)
                , SA.y1 (String.fromFloat b1.position.y)
                , SA.x2 (String.fromFloat b2.position.x)
                , SA.y2 (String.fromFloat b2.position.y)
                , SA.stroke "#0f0"
                , SA.strokeWidth "2"
                ]
                []

        _ ->
            Svg.g [] []


renderBall : Ball -> Svg Msg
renderBall ball =
    Svg.circle
        [ SA.cx (String.fromFloat ball.position.x)
        , SA.cy (String.fromFloat ball.position.y)
        , SA.r (String.fromFloat ballRadius)
        , SA.fill "#666"
        , SA.class "cursor-pointer"
        , Pointer.onDown
            (\event ->
                let
                    ( x, y ) =
                        event.pointer.offsetPos
                in
                PointerDown ball.id x y
            )
        ]
        []


subscriptions : Model -> Sub Msg
subscriptions model =
    Browser.Events.onAnimationFrameDelta (\millis -> Tick (millis / 1000))


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        }
