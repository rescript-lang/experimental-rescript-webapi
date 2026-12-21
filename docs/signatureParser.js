const tokenize = (input) =>
  input
    .split(/(=>|[<>,])/g)
    .map((token) => token.trim())
    .filter(Boolean);

export const parseSignature = (input) => {
  const tokens = tokenize(input);
  let index = 0;

  const parseNode = () => {
    const path = tokens[index++];
    const genericTypeParameters = [];
    if (tokens[index] === "<") {
      index++;
      while (tokens[index] !== ">") {
        genericTypeParameters.push(parseNode());
        if (tokens[index] === ",") index++;
      }
      index++;
    }

    const type = { kind: "constructor", path, genericTypeParameters };
    if (tokens[index] === "=>") {
      index++;
      return {
        kind: "function",
        parameters: [{ optional: false, type }],
        returnType: parseNode(),
      };
    }
    return type;
  };

  const signature = parseNode();
  if (index !== tokens.length) {
    throw new Error(`Unexpected token in documentation signature: ${tokens[index]}`);
  }
  return signature;
};
