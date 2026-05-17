#!/bin/bash

# ==============================================================================
# RISC-V High Precision Code Base - LFX Mentorship Coding Challenge
# Program: Conway's Game of Life (Terminal Demonstration)
# Author: Diego Fernando Mancera Gómez
# Description: A lightweight Bash implementation showcasing iterative state 
#              evaluation and grid matrix rendering for terminal screens.
# ==============================================================================

# Grid Dimensions
ROWS=20
COLS=40
GENERATIONS=50
DELAY=0.1

# Initialize Grid Matrices (Using 1D indexed arrays to simulate 2D matrices)
declare -A GRID
declare -A NEXT_GRID

# ------------------------------------------------------------------------------
# SECTION 1: ITERATION - Grid Initialization
# Demonstrates pure iterative loops to seed the starting state (Glider Gun / Random)
# ------------------------------------------------------------------------------
initialize_grid() {
    for ((i=0; i<ROWS; i++)); do
        for ((j=0; j<COLS; j++)); do
            # Randomly seed around 25% of the board as alive (1)
            if [ $((RANDOM % 4)) -eq 0 ]; then
                GRID[$i,$j]=1
            else
                GRID[$i,$j]=0
            fi
        done
    done
}

# ------------------------------------------------------------------------------
# SECTION 2: ITERATION - Render Engine
# Iterates through the matrix arrays to print symbols representing state cell updates
# ------------------------------------------------------------------------------
display_grid() {
    clear
    echo "=== LFX Mentorship: RISC-V Coding Challenge ==="
    echo "=== Conway's Game of Life - Generation: $1 ==="
    
    for ((i=0; i<ROWS; i++)); do
        line=""
        for ((j=0; j<COLS; j++)); do
            if [ ${GRID[$i,$j]} -eq 1 ]; then
                line="${line}█" # Live cell symbol
            else
                line="${line} " # Dead cell symbol
            fi
        done
        echo "$line"
    done
}

# ------------------------------------------------------------------------------
# SECTION 3: ITERATION - Neighborhood Scan & Matrix Operations
# Core logic executing neighborhood updates using relative matrix indexes
# ------------------------------------------------------------------------------
count_neighbors() {
    local row=$1
    local col=$2
    local count=0

    # Nested loops iterating over the 3x3 block around the target cell
    for ((r=-1; r<=1; r++)); do
        for ((c=-1; c<=1; c++)); do
            # Skip checking the target cell itself
            if [ $r -eq 0 ] && [ $c -eq 0 ]; then
                continue
            fi

            # Handle edge wrapping (Toroidal Array Structure)
            local check_r=$(( (row + r + ROWS) % ROWS ))
            local check_c=$(( (col + c + COLS) % COLS ))

            if [ ${GRID[$check_r,$check_c]} -eq 1 ]; then
                ((count++))
            fi
        done
    done
    echo $count
}

# ------------------------------------------------------------------------------
# SECTION 4: ITERATION - State Rules Lifecycle Execution
# Main evolution loop updating state machine records based on neighbor constraints
# ------------------------------------------------------------------------------
evolve() {
    for ((i=0; i<ROWS; i++)); do
        for ((j=0; j<COLS; j++)); do
            local neighbors=$(count_neighbors $i $j)
            local current_state=${GRID[$i,$j]}

            # Apply Conway's official rules of cellular automata
            if [ $current_state -eq 1 ]; then
                if [ $neighbors -lt 2 ] || [ $neighbors -gt 3 ]; then
                    NEXT_GRID[$i,$j]=0 # Underpopulation or Overpopulation death
                else
                    NEXT_GRID[$i,$j]=1 # Survival
                fi
            else
                if [ $neighbors -eq 3 ]; then
                    NEXT_GRID[$i,$j]=1 # Reproduction birth
                else
                    NEXT_GRID[$i,$j]=0 # Stays dead
                fi
            fi
        done
    done

    # Copy NEXT_GRID buffer state back into core operational GRID array
    for ((i=0; i<ROWS; i++)); do
        for ((j=0; j<COLS; j++)); do
            GRID[$i,$j]=${NEXT_GRID[$i,$j]}
        done
    done
}

# ==============================================================================
# MAIN PROGRAM EXECUTION LOOP
# ==============================================================================
initialize_grid

for ((g=1; g<=GENERATIONS; g++)); do
    display_grid $g
    evolve
    sleep $DELAY
done

echo "Simulation Completed Successfully."