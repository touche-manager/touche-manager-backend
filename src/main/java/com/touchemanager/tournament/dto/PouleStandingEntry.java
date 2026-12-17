package com.touchemanager.tournament.dto;

public record PouleStandingEntry(
        Long athleteId,
        String fullName,
        String club,
        int pouleNumber,
        int victories,
        int touchesScored,
        int touchesReceived,
        int indicator,  // touchesScored - touchesReceived
        int bouts       // finished poule bouts fought, for the V/M victory index
) {}
