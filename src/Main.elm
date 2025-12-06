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


-- World Constants


gravity : Float
gravity =
    200.0


maxDeltaTime : Float
maxDeltaTime =
    0.033


-- Ball Constants


ballMass : Float
ballMass =
    1.0


ballRadius : Float
ballRadius =
    15.0


ballDampingFactor : Float
ballDampingFactor =
    0.99


-- Strand Constants


strandRestLength : Float
strandRestLength =
    100.0


strandStiffnessFactor : Float
strandStiffnessFactor =
    50.0


strandMaxLength : Float
strandMaxLength =
    150.0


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
              , position = { x = 300, y = 500 }
              , velocity = { x = 0, y = 0 }
              }
            , { id = 2
              , position = { x = 400, y = 500 }
              , velocity = { x = 0, y = 0 }
              }
            , { id = 3
              , position = { x = 500, y = 500 }
              , velocity = { x = 0, y = 0 }
              }
            , { id = 4
              , position = { x = 400, y = 400 }
              , velocity = { x = 0, y = 0 }
              }
            , { id = 5
              , position = { x = 550, y = 300 }
              , velocity = { x = 0, y = 0 }
              }
            ]
                |> List.map (\b -> ( b.id, b ))
                |> Dict.fromList
    in
    ( { balls = initialBalls
      , strands =
            [ { ball1 = 1, ball2 = 2 }
            , { ball1 = 2, ball2 = 3 }
            , { ball1 = 2, ball2 = 4 }
            , { ball1 = 4, ball2 = 5 }
            ]
      , nextBallId = 6
      , svgWidth = 800
      , svgHeight = 600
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

        -- Step 1: Update physics
        ballsAfterPhysics =
            model.balls
                |> Dict.map
                    (\id ball ->
                        if Just id == draggedBallId then
                            ball

                        else
                            updateBallPhysics dt model.svgHeight model.balls model.strands ball
                    )

        -- Step 2: Enforce strand length constraints
        ballsAfterConstraints =
            applyStrandConstraints draggedBallId model.strands ballsAfterPhysics
    in
    { model | balls = ballsAfterConstraints }


applyStrandConstraints : Maybe BallId -> List Strand -> Dict BallId Ball -> Dict BallId Ball
applyStrandConstraints draggedBallId strands balls =
    strands
        |> List.foldl
            (\strand currentBalls ->
                case ( Dict.get strand.ball1 currentBalls, Dict.get strand.ball2 currentBalls ) of
                    ( Just b1, Just b2 ) ->
                        let
                            currentDist =
                                distanceBetween b1.position b2.position
                        in
                        -- Only fix if exceeds max length
                        if currentDist > strandMaxLength then
                            let
                                direction =
                                    vectorBetween b1.position b2.position

                                unitDir =
                                    { x = direction.x / currentDist
                                    , y = direction.y / currentDist
                                    }

                                -- If b1 is dragged, move b2 to follow
                                -- If b2 is dragged, move b1 to follow
                                -- If neither dragged, move both equally
                                ( updatedB1, updatedB2 ) =
                                    if Just b1.id == draggedBallId then
                                        -- b1 dragged, move b2 to maxLength from b1
                                        let
                                            newB2Pos =
                                                { x = b1.position.x + unitDir.x * strandMaxLength
                                                , y = b1.position.y + unitDir.y * strandMaxLength
                                                }
                                        in
                                        ( b1, { b2 | position = newB2Pos } )

                                    else if Just b2.id == draggedBallId then
                                        -- b2 dragged, move b1 to maxLength from b2
                                        let
                                            newB1Pos =
                                                { x = b2.position.x - unitDir.x * strandMaxLength
                                                , y = b2.position.y - unitDir.y * strandMaxLength
                                                }
                                        in
                                        ( { b1 | position = newB1Pos }, b2 )

                                    else
                                        -- Neither dragged, split difference
                                        let
                                            midpoint =
                                                { x = (b1.position.x + b2.position.x) / 2
                                                , y = (b1.position.y + b2.position.y) / 2
                                                }

                                            halfMax =
                                                strandMaxLength / 2

                                            newB1Pos =
                                                { x = midpoint.x - unitDir.x * halfMax
                                                , y = midpoint.y - unitDir.y * halfMax
                                                }

                                            newB2Pos =
                                                { x = midpoint.x + unitDir.x * halfMax
                                                , y = midpoint.y + unitDir.y * halfMax
                                                }
                                        in
                                        ( { b1 | position = newB1Pos }, { b2 | position = newB2Pos } )
                            in
                            currentBalls
                                |> Dict.insert b1.id updatedB1
                                |> Dict.insert b2.id updatedB2

                        else
                            currentBalls

                    _ ->
                        currentBalls
            )
            balls


getDraggedBallId : DragState -> Maybe BallId
getDraggedBallId dragState =
    case dragState of
        NotDragging ->
            Nothing

        Dragging info ->
            Just info.ballId


distanceBetween : Position -> Position -> Float
distanceBetween p1 p2 =
    let
        dx =
            p2.x - p1.x

        dy =
            p2.y - p1.y
    in
    sqrt (dx * dx + dy * dy)


vectorBetween : Position -> Position -> Vector
vectorBetween fromPos toPos =
    { x = toPos.x - fromPos.x
    , y = toPos.y - fromPos.y
    }


calculateSpringForce : Ball -> Ball -> Vector
calculateSpringForce thisBall otherBall =
    let
        -- Current distance between balls
        currentLength =
            distanceBetween thisBall.position otherBall.position

        -- How far from rest length (positive = stretched, negative = compressed)
        extension =
            currentLength - strandRestLength

        -- Direction from this ball toward other ball
        directionToOther =
            vectorBetween thisBall.position otherBall.position

        -- Normalize to unit vector
        unitDirection =
            if currentLength > 0 then
                { x = directionToOther.x / currentLength
                , y = directionToOther.y / currentLength
                }
            else
                { x = 0, y = 0 }

        -- Force magnitude: bigger extension = bigger force
        forceMagnitude =
            strandStiffnessFactor * extension

        -- If stretched (extension > 0): pull toward other ball (positive force in direction)
        -- If compressed (extension < 0): push away from other ball (negative force in direction)
        force =
            { x = unitDirection.x * forceMagnitude
            , y = unitDirection.y * forceMagnitude
            }
    in
    force


updateBallPhysics : Float -> Float -> Dict BallId Ball -> List Strand -> Ball -> Ball
updateBallPhysics dt groundLevel balls strands ball =
    let
        -- Gravity force (downward)
        gravityForce =
            { x = 0
            , y = ballMass * gravity
            }

        -- Spring forces from all connected strands
        springForces =
            strands
                |> List.filter (\s -> s.ball1 == ball.id || s.ball2 == ball.id)
                |> List.filterMap
                    (\strand ->
                        let
                            otherBallId =
                                if strand.ball1 == ball.id then
                                    strand.ball2

                                else
                                    strand.ball1
                        in
                        Dict.get otherBallId balls
                            |> Maybe.map (\otherBall -> calculateSpringForce ball otherBall)
                    )
                |> List.foldl addVectors { x = 0, y = 0 }

        -- Total force
        totalForce =
            addVectors gravityForce springForces

        -- Acceleration (F = ma, so a = F/m)
        acceleration =
            { x = totalForce.x / ballMass
            , y = totalForce.y / ballMass
            }

        -- Update velocity
        newVelocity =
            { x = ball.velocity.x + acceleration.x * dt
            , y = ball.velocity.y + acceleration.y * dt
            }

        -- Apply damping
        dampedVelocity =
            { x = newVelocity.x * ballDampingFactor
            , y = newVelocity.y * ballDampingFactor
            }

        -- Update position
        newPosition =
            { x = ball.position.x + dampedVelocity.x * dt
            , y = ball.position.y + dampedVelocity.y * dt
            }

        -- Ground collision (Y-axis only)
        maxY =
            groundLevel - ballRadius

        finalY =
            min newPosition.y maxY

        finalVelocityY =
            if finalY >= maxY then
                0

            else
                dampedVelocity.y
    in
    { ball
        | position = { x = newPosition.x, y = finalY }
        , velocity = { x = dampedVelocity.x, y = finalVelocityY }
    }


addVectors : Vector -> Vector -> Vector
addVectors v1 v2 =
    { x = v1.x + v2.x
    , y = v1.y + v2.y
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
    Browser.Events.onAnimationFrameDelta (\millis -> Tick (min (millis / 1000) maxDeltaTime))


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        }
