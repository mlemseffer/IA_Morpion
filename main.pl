:- dynamic board/1. % permet l'assertion et le retrait de faits board/1

play(Player):-  write('New turn for:'), writeln(Player),
    		board(Board), % instanciate the board from the knowledge base 
    		(	
            	Player = 'x' ->  
            	ia(Board, Move,Player) % ask the AI for a move, that is, an index for the Player;
            	;   
            	human_move(Board,Move)
            ),
    	    playMove(Board,Move,NewBoard,Player), % Play the move and get the result in a new Board
		    applyIt(Board, NewBoard), % Remove the old board from the KB and store the new one
    		displayBoard,
            (   checkWin(NewBoard, Player)
            ->  format('~w gagne !~n', [Player])
            ;   changePlayer(Player, NextPlayer),
                play(NextPlayer)
            ).

%Changement du joueur
changePlayer('x','o').
changePlayer('o','x').

%Lecture d'une case
readCell(Cell) :- var(Cell), write("_").
readCell(Cell) :- not(var(Cell)), write(Cell).

%Lecture d'un index du tableau
displayCell(Index, Board) :- nth0(Index,Board,Val), readCell(Val).

%Lecture du tableau
displayBoard :- board(Board), writeln(''),
    			writeln('  0 | 1 | 2 '),
    			writeln(' -----------'), I is 0*0,
    			displayCell(I,Board), write("|"), displayCell(1,Board), write('|'), displayCell(2,Board), writeln(''),
    			writeln(' -----------'),
    			displayCell(3,Board), write('|'), displayCell(4,Board), write('|'), displayCell(5,Board), writeln(''),
    			writeln(' -----------'),
    			displayCell(6,Board), write('|'), displayCell(7,Board), write('|'), displayCell(8,Board), writeln(''),
    			writeln(' -----------'),
    			writeln('').

%Ia aléatoire pour l'instant
ia(Board, Index, _) :- repeat, Index is random(9), nth0(Index,Board,Elem), var(Elem).    

playMove(Board,Move,NewBoard,Player) :- nth0(Move,Board,Elem), var(Elem), copy_term(Board,NewBoard), nth0(Move, NewBoard, Player).
playMove(Board, Move, Board, _) :- nth0(Move, Board, Cell), nonvar(Cell), fail.

%Nouvelle Board
applyIt(Board, NewBoard) :-
    retract(board(Board)),
    assert(board(NewBoard)).

%CheckWin
winLine([0, 1, 2]).
winLine([3, 4, 5]).
winLine([6, 7, 8]).
winLine([0, 3, 6]).
winLine([1, 4, 7]).
winLine([2, 5, 8]).
winLine([0, 4, 8]).
winLine([2, 4, 6]).

checkWin(Board, Player) :-
    winLine([A,B,C]),
    nth0(A, Board, VA),
    nth0(B, Board, VB),
    nth0(C, Board, VC),
    nonvar(VA), nonvar(VB), nonvar(VC), 
    VA == Player,
    VB == Player,
    VC == Player.

human_move(Board, Move) :-
    repeat,
    write('Votre coup (0-8) : '),
    read(Move),
    (   integer(Move), I is 0+0,
        between(I, 8, Move),
        nth0(Move, Board, Cell),
        var(Cell)
    ->  !
    ;   writeln('Coup invalide, réessayez.'), fail
    ).

%%%%% Start the game! 
init :- length(Board,9), assert(board(Board)), play('x').
