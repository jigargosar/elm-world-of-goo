module Main exposing (main)

import Browser
import Browser.Events
import Dict exposing (Dict)
import Html exposing (Html)
import Svg exposing (Svg, circle, svg)
import Svg.Attributes exposing (cx, cy, fill, height, r, viewBox, width)
import Time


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


type alias Model =
    { balls : Dict BallId Ball
    , nextBallId : BallId
    , svgWidth : Float
    , svgHeight : Float
    , gravity : Float
    }


type Msg
    = Tick Float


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
      , nextBallId = 5
      , svgWidth = 800
      , svgHeight = 600
      , gravity = 200.0
      }
    , Cmd.none
    )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        Tick deltaMs ->
            let
                dt =
                    deltaMs / 1000

                updatedBalls =
                    model.balls
                        |> Dict.map (\_ ball -> updateBallPhysics dt model.gravity model.svgHeight ball)
            in
            ( { model | balls = updatedBalls }, Cmd.none )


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
    svg
        [ viewBox ("0 0 " ++ String.fromFloat model.svgWidth ++ " " ++ String.fromFloat model.svgHeight)
        , width (String.fromFloat model.svgWidth)
        , height (String.fromFloat model.svgHeight)
        ]
        (model.balls
            |> Dict.values
            |> List.map renderBall
        )


renderBall : Ball -> Svg Msg
renderBall ball =
    circle
        [ cx (String.fromFloat ball.position.x)
        , cy (String.fromFloat ball.position.y)
        , r (String.fromFloat ballRadius)
        , fill "#666"
        ]
        []


subscriptions : Model -> Sub Msg
subscriptions model =
    Browser.Events.onAnimationFrameDelta Tick


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        }
