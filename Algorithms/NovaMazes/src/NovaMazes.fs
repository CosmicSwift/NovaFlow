// NovaMazes: Dijkstra Pathfinding Engine for NovaFlow (.nvf)
open System
open System.Collections.Generic

type Cell =
    | Void      // Open walkable space (cost: 1)
    | Nebula    // High-resistance space (cost: 3)
    | Umbral    // Impassable wall
    | Star      // Start node
    | Lux       // Target goal node

type Coord = { Row: int; Col: int }

type NovaGrid = {
    Rows: int
    Cols: int
    Cells: Cell[,]
    Start: Coord
    Goal: Coord
}

/// Parses a NovaFlow (.nf) maze definition into a structured grid
let parseNovaFlowMaze (nfSource: string) : NovaGrid =
    let lines =
        nfSource.Split([| '\r'; '\n' |], StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun l -> l.Trim())
        |> Array.filter (fun l -> not (l.StartsWith("#")) && l.Length > 0)

    let rows = lines.Length
    let cols = lines.[0].Length
    let grid = Array2D.create rows cols Void
    let mutable startNode = { Row = 0; Col = 0 }
    let mutable goalNode = { Row = 0; Col = 0 }

    for r in 0 .. rows - 1 do
        for c in 0 .. cols - 1 do
            let cell =
                match lines.[r].[c] with
                | '#' -> Umbral
                | '~' -> Nebula
                | 'S' ->
                    startNode <- { Row = r; Col = c }
                    Star
                | 'G' ->
                    goalNode <- { Row = r; Col = c }
                    Lux
                | _ -> Void
            grid.[r, c] <- cell

    { Rows = rows; Cols = cols; Cells = grid; Start = startNode; Goal = goalNode }

/// Returns valid orthogonal neighbors and their traversal costs
let getNeighbors (grid: NovaGrid) (pos: Coord) : (Coord * int) list =
    let directions = [ (-1, 0); (1, 0); (0, -1); (0, 1) ]
    directions
    |> List.choose (fun (dr, dc) ->
        let nr, nc = pos.Row + dr, pos.Col + dc
        if nr >= 0 && nr < grid.Rows && nc >= 0 && nc < grid.Cols then
            match grid.Cells.[nr, nc] with
            | Umbral -> None
            | Nebula -> Some ({ Row = nr; Col = nc }, 3)

            | Void | Star | Lux -> Some ({ Row = nr; Col = nc }, 1)
        else
            None)

/// Executes Dijkstra's Algorithm to find the lowest-cost path
let findShortestPath (grid: NovaGrid) : (Coord list * int) option =
    let dist = Dictionary<Coord, int>()
    let prev = Dictionary<Coord, Coord>()
    let pq = PriorityQueue<Coord, int>()

    dist.[grid.Start] <- 0
    pq.Enqueue(grid.Start, 0)

    let mutable found = false

    while pq.Count > 0 && not found do
        let current = pq.Dequeue()

        if current = grid.Goal then
            found <- true
        else
            let currentCost = dist.[current]
            for (neighbor, stepCost) in getNeighbors grid current do
                let newCost = currentCost + stepCost
                let oldCost = if dist.ContainsKey(neighbor) then dist.[neighbor] else Int32.MaxValue

                if newCost < oldCost then
                    dist.[neighbor] <- newCost
                    prev.[neighbor] <- current
                    pq.Enqueue(neighbor, newCost)

    if not found then
        None
    else
        let rec reconstructPath acc curr =
            if curr = grid.Start then curr :: acc
            else reconstructPath (curr :: acc) prev.[curr]

        Some (reconstructPath [] grid.Goal, dist.[grid.Goal])

/// Emits the solved path in NovaFlow stream syntax
let emitNovaFlowStream (grid: NovaGrid) (result: (Coord list * int) option) =
    printfn "pulse NovaMazes.Dijkstra {"
    match result with
    | None ->
        printfn "  emit status ~> \"UNREACHABLE_LUX\""
    | Some (path, totalCost) ->
        let pathSet = Set.ofList path
        printfn "  emit cost ~> %d" totalCost
        printfn "  emit steps ~> %d" (path.Length - 1)
        printfn "  stream route ~> ["
        for r in 0 .. grid.Rows - 1 do
            printf "    \""
            for c in 0 .. grid.Cols - 1 do
                let coord = { Row = r; Col = c }
                let ch =
                    if coord = grid.Start then 'S'
                    elif coord = grid.Goal then 'G'
                    elif pathSet.Contains(coord) then '*'
                    else
                        match grid.Cells.[r, c] with
                        | Umbral -> '#'
                        | Nebula -> '~'
                        | _ -> '.'
                printf "%c" ch
            printfn "\""
        printfn "  ]"
    printfn "}"

// --- Execution Example ---
let sampleNovaMaze = """
# NovaMazes Sector 01 (.nf layout)
S..#....
.~.#.##.
.~...~..
.###~##.
...#...G
"""

let mazeGrid = parseNovaFlowMaze sampleNovaMaze
let solution = findShortestPath mazeGrid
emitNovaFlowStream mazeGrid solution
