import Testing
@testable import HundredChallenge

@Test func challengeCreation() {
    let challenge = Challenge(name: "Push-ups", emoji: "💪", goalCount: 100)
    #expect(challenge.name == "Push-ups")
    #expect(challenge.goalCount == 100)
    #expect(challenge.currentCount == 0)
    #expect(challenge.progress == 0.0)
    #expect(!challenge.isCompleted)
}

@Test func challengeProgress() {
    let challenge = Challenge(name: "Squats", goalCount: 50)
    challenge.currentCount = 25
    #expect(challenge.progress == 0.5)
    challenge.currentCount = 50
    #expect(challenge.isCompleted)
}

@Test func reversedChallenge() {
    let challenge = Challenge(name: "Quit Smoking", isReversed: true, category: .quit)
    #expect(challenge.isReversed)
    #expect(challenge.category == .quit)
}
