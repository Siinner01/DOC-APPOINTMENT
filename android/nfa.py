class NFA:
    def __init__(self):
        self.states = {'q0', 'q1'}
        self.start_state = 'q0'
        self.accept_states = {'q0'}
    
    def transition(self, state, input_symbol):
        if state == 'q0':
            if input_symbol in {'0', '1'}:
                return {'q1'}
        elif state == 'q1':
            return {'q0'}
        return set()

    def accept(self, input_string):
        current_states = {self.start_state}
        for symbol in input_string:
            next_states = set()
            for state in current_states:
                next_states.update(self.transition(state, symbol))
            current_states = next_states
        return bool(current_states.intersection(self.accept_states))

# Example usage
if __name__ == '__main__':
    nfa = NFA()
    test_strings = ["", "0", "1", "00", "11", "0101"]
    for string in test_strings:
        result = nfa.accept(string)
        print(f"Input: {string} → {'Accepted' if result else 'Rejected'}")